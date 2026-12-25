# Legacy browser detector demo (offline copy)

This folder keeps the old on-browser ONNX object-detection demo.

| File | What it is |
|---|---|
| `detector.html` | Single-file detector page (loads `model.onnx` and `sample.jpg`) |
| `model.onnx` | YOLO model for the browser demo (12 MB) |
| `sample.jpg` | Sample packet photo |

This demo is **not** served by the live Worker. The live backend is the
Cloudflare Worker in `infra/worker/`. The phone app in `mobile/` uses on-device
TFLite (`mobile/assets/models/yolov8n.tflite`), not this ONNX file.

To try it locally, serve this folder with any static web server, for example:

```bash
python -m http.server 8080
# then open http://127.0.0.1:8080/detector.html
```
