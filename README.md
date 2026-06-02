# 202604 YOLO AI Service

Standalone YOLO WebUI service for image, video, webcam, media URL, and YouTube detection.

## Features

- FastAPI backend for YOLO inference
- Web UI at `/yolo`
- Upload image and video
- Remote media URL preview and detection
- YouTube preview via proxied stream
- Webcam preview and frame-by-frame detection
- GPU support through PyTorch and Ultralytics

## Project Layout

- `app/main.py`: FastAPI app and YOLO endpoints
- `static/`: YOLO page assets
- `run_webui.py`: local entrypoint
- `scripts/start_yolo_webui_wsl.ps1`: start or stop the service from Windows
- `scripts/wsl/run_yolo_webui.sh`: run the app inside WSL

## Python Setup

Install PyTorch first using the official selector for your CUDA environment:

- [PyTorch install guide](https://pytorch.org/get-started/locally/)

Then install the app dependencies:

```bash
pip install -r requirements.txt
```

## Local Run

```bash
python run_webui.py
```

Open:

- [http://127.0.0.1:8000/yolo](http://127.0.0.1:8000/yolo)

## WSL Run

From Windows PowerShell:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\start_yolo_webui_wsl.ps1
```

Stop:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\start_yolo_webui_wsl.ps1 -Stop
```

## Models

By default the UI exposes these model names when the files exist in the repo root or the runtime environment:

- `yolo26n.pt`
- `yolov8x.pt`

Model files are intentionally gitignored.
