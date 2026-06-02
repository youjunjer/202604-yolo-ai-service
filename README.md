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
- `scripts/wsl/install_yolo_systemd_service.sh`: install the WSL systemd service
- `scripts/deploy_yolo_webui.ps1`: fast-forward pull and restart the service
- `scripts/install_yolo_autodeploy_task.ps1`: install a Windows scheduled task for auto deploy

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

## Auto Restart

Install the WSL systemd service:

```powershell
wsl -d YOLO -u root -- bash -lc "cd /mnt/f/GoogleDrv/AI_codex/202604_YOLO && bash scripts/wsl/install_yolo_systemd_service.sh"
```

Once installed, the service will restart automatically if it crashes.

## Auto Deploy

Install the Windows scheduled task:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\install_yolo_autodeploy_task.ps1
```

This task checks GitHub every 5 minutes, pulls fast-forward updates, and restarts the YOLO service when needed.
```

## Models

By default the UI exposes these model names when the files exist in the repo root or the runtime environment:

- `yolo26n.pt`
- `yolov8x.pt`

Model files are intentionally gitignored.
