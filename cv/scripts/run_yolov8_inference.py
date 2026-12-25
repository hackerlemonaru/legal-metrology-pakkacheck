import os, json, time
import cv2
import numpy as np
from ai_edge_litert.interpreter import Interpreter

CLASS_MAP = {
    0: "pdp",
    1: "barcode",
    2: "nutrition_table",
    3: "coin"
}

CLASS_THRESHOLDS = {
    0: 0.15, # pdp (provisional)
    1: 0.40, # barcode
    2: 0.35, # nutrition_table
    3: 0.25  # coin (verified from MODEL_FP16_FP32_TEAM_REPORT.md)
}

def letterbox_image(image, target_size=(640, 640), fill_value=114):
    """Resize and pad image to target_size maintaining aspect ratio."""
    h, w = image.shape[:2]
    th, tw = target_size
    scale = min(tw / w, th / h)
    nw, nh = int(round(w * scale)), int(round(h * scale))

    resized = cv2.resize(image, (nw, nh), interpolation=cv2.INTER_LINEAR)
    padded = np.full((th, tw, 3), fill_value, dtype=np.uint8)

    dx = (tw - nw) // 2
    dy = (th - nh) // 2
    padded[dy:dy + nh, dx:dx + nw] = resized

    return padded, scale, dx, dy

def nms_boxes(boxes, scores, iou_threshold=0.50):
    """Pure numpy class-wise Non-Maximum Suppression (NMS)."""
    if len(boxes) == 0:
        return []
    
    x1 = boxes[:, 0]
    y1 = boxes[:, 1]
    x2 = boxes[:, 2]
    y2 = boxes[:, 3]
    areas = (x2 - x1) * (y2 - y1)
    order = scores.argsort()[::-1]

    keep = []
    while order.size > 0:
        i = order[0]
        keep.append(i)
        if order.size == 1:
            break

        xx1 = np.maximum(x1[i], x1[order[1:]])
        yy1 = np.maximum(y1[i], y1[order[1:]])
        xx2 = np.minimum(x2[i], x2[order[1:]])
        yy2 = np.minimum(y2[i], y2[order[1:]])

        w = np.maximum(0.0, xx2 - xx1)
        h = np.maximum(0.0, yy2 - yy1)
        intersection = w * h
        union = areas[i] + areas[order[1:]] - intersection
        iou = intersection / np.maximum(union, 1e-6)

        inds = np.where(iou <= iou_threshold)[0]
        order = order[inds + 1]

    return keep

class YoloV8Detector:
    def __init__(self, model_path="mobile/assets/models/yolov8n.tflite"):
        self.model_path = model_path
        self.interpreter = Interpreter(model_path=model_path)
        self.interpreter.allocate_tensors()
        self.input_details = self.interpreter.get_input_details()
        self.output_details = self.interpreter.get_output_details()
        self.input_shape = self.input_details[0]['shape'] # [1, 640, 640, 3]

    def predict(self, image_path, iou_thresh=0.50):
        img_bgr = cv2.imread(image_path)
        if img_bgr is None:
            raise Exception(f"Cannot read image: {image_path}")
        
        orig_h, orig_w = img_bgr.shape[:2]

        # 1. Preprocessing: Letterbox + RGB + /255
        padded_bgr, scale, dx, dy = letterbox_image(img_bgr, (640, 640))
        img_rgb = cv2.cvtColor(padded_bgr, cv2.COLOR_BGR2RGB)
        input_tensor = (img_rgb.astype(np.float32) / 255.0)[np.newaxis, ...]

        # 2. Invoke TFLite Model
        t0 = time.perf_counter()
        self.interpreter.set_tensor(self.input_details[0]['index'], input_tensor)
        self.interpreter.invoke()
        raw_output = self.interpreter.get_tensor(self.output_details[0]['index']) # [1, 8, 8400]
        inference_time_ms = (time.perf_counter() - t0) * 1000

        # 3. Output decoding: [8400, 8]
        preds = raw_output[0].T # Transpose to [8400, 8]
        # Channels: 0..3 = normalized cx, cy, w, h; 4 = pdp, 5 = barcode, 6 = nutrition, 7 = coin
        boxes_norm = preds[:, :4]
        class_scores = preds[:, 4:]

        final_detections = []

        # 4. Class-wise thresholding & NMS
        for class_id in range(4):
            class_name = CLASS_MAP[class_id]
            thresh = CLASS_THRESHOLDS[class_id]
            scores = class_scores[:, class_id]
            mask = scores >= thresh

            if not np.any(mask):
                continue

            c_boxes_norm = boxes_norm[mask]
            c_scores = scores[mask]

            # Convert normalized coordinates (0..1 in 640x640 space) to pixels in 640x640 space
            x_center_640 = c_boxes_norm[:, 0] * 640.0
            y_center_640 = c_boxes_norm[:, 1] * 640.0
            box_w_640 = c_boxes_norm[:, 2] * 640.0
            box_h_640 = c_boxes_norm[:, 3] * 640.0

            x1_640 = x_center_640 - box_w_640 / 2.0
            y1_640 = y_center_640 - box_h_640 / 2.0
            x2_640 = x_center_640 + box_w_640 / 2.0
            y2_640 = y_center_640 + box_h_640 / 2.0

            # Un-pad and scale back to original image
            x1_orig = np.clip((x1_640 - dx) / scale, 0, orig_w)
            y1_orig = np.clip((y1_640 - dy) / scale, 0, orig_h)
            x2_orig = np.clip((x2_640 - dx) / scale, 0, orig_w)
            y2_orig = np.clip((y2_640 - dy) / scale, 0, orig_h)

            boxes_orig = np.column_stack([x1_orig, y1_orig, x2_orig, y2_orig])

            # Apply NMS
            keep_indices = nms_boxes(boxes_orig, c_scores, iou_threshold=iou_thresh)

            for idx in keep_indices:
                box = boxes_orig[idx]
                score = float(c_scores[idx])
                final_detections.append({
                    "class_id": class_id,
                    "class_name": class_name,
                    "confidence": round(score, 4),
                    "box_xyxy": [round(float(coord), 2) for coord in box],
                    "width": round(float(box[2] - box[0]), 2),
                    "height": round(float(box[3] - box[1]), 2),
                })

        return {
            "image_path": image_path,
            "original_resolution": [orig_w, orig_h],
            "inference_time_ms": round(inference_time_ms, 2),
            "detections_count": len(final_detections),
            "detections": final_detections
        }

def draw_detections(image_path, detections, output_path):
    img = cv2.imread(image_path)
    colors = {
        0: (255, 120, 0),  # pdp: blue-ish
        1: (0, 165, 255),  # barcode: orange
        2: (0, 255, 255),  # nutrition: yellow
        3: (0, 200, 0),    # coin: green
    }

    for det in detections:
        cid = det['class_id']
        cname = det['class_name']
        conf = det['confidence']
        x1, y1, x2, y2 = [int(round(c)) for c in det['box_xyxy']]
        color = colors.get(cid, (0, 255, 0))

        cv2.rectangle(img, (x1, y1), (x2, y2), color, 3)
        label = f"{cname.upper()}: {conf:.2f}"
        cv2.putText(img, label, (x1, max(y1 - 10, 25)), cv2.FONT_HERSHEY_SIMPLEX, 0.7, color, 2)

    os.makedirs(os.path.dirname(output_path), exist_ok=True)
    cv2.imwrite(output_path, img)
    print(f"Saved annotated image: {output_path}")

if __name__ == "__main__":
    detector = YoloV8Detector("mobile/assets/models/yolov8n.tflite")

    test_images = [
        ("cv/test_images/tata_salt_r10_test.jpg", "cv/test_results/real_yolo_tata_salt_annotated.jpg", "cv/test_results/real_yolo_tata_salt_inference.json"),
        ("C:/Users/aryan/OneDrive/Documents/scrapper/cv/dataset/sources/packets/salt/web_aashirvaad_01.jpg", "cv/test_results/real_yolo_aashirvaad_annotated.jpg", "cv/test_results/real_yolo_aashirvaad_inference.json"),
        ("C:/Users/aryan/OneDrive/Documents/scrapper/cv/dataset/sources/packets/sugar/8906008812190_front.jpg", "cv/test_results/real_yolo_sugar_annotated.jpg", "cv/test_results/real_yolo_sugar_inference.json"),
    ]

    for in_img, out_annot, out_json in test_images:
        if os.path.exists(in_img):
            print(f"\nRunning YOLOv8-nano inference on: {in_img}")
            result = detector.predict(in_img)
            draw_detections(in_img, result['detections'], out_annot)
            with open(out_json, "w") as f:
                json.dump(result, f, indent=2)
            print(f"Saved detection result JSON: {out_json}")
            print(f"Found {result['detections_count']} objects in {result['inference_time_ms']} ms")
            for d in result['detections']:
                print(f"  - [{d['class_name'].upper()}] conf={d['confidence']:.2f}, box={d['box_xyxy']}")
