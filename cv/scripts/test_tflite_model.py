from ai_edge_litert.interpreter import Interpreter
import numpy as np

def inspect_model(model_path):
    print(f"Loading TFLite model from {model_path}...")
    interp = Interpreter(model_path=model_path)
    interp.allocate_tensors()

    input_details = interp.get_input_details()
    output_details = interp.get_output_details()

    print("\n--- INPUT DETAILS ---")
    for idx, inp in enumerate(input_details):
        print(f"Input {idx}: name='{inp['name']}', shape={inp['shape']}, dtype={inp['dtype']}")

    print("\n--- OUTPUT DETAILS ---")
    for idx, out in enumerate(output_details):
        print(f"Output {idx}: name='{out['name']}', shape={out['shape']}, dtype={out['dtype']}")

    # Dummy inference test
    dummy_input = np.zeros(input_details[0]['shape'], dtype=np.float32)
    interp.set_tensor(input_details[0]['index'], dummy_input)
    interp.invoke()
    output_data = interp.get_tensor(output_details[0]['index'])
    print(f"\nDummy inference successful! Output tensor shape: {output_data.shape}, min: {output_data.min()}, max: {output_data.max()}")

if __name__ == "__main__":
    inspect_model("mobile/assets/models/yolov8n.tflite")
