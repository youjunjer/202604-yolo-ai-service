# 202604 YOLO AI Service

FastAPI + Ultralytics YOLO WebUI for image, video, webcam, media URL, and YouTube object detection.

Production reference:

- Public URL: `https://yolo.mqttgo.io/yolo`
- Windows host: `S30-5080`
- WSL distribution: `YOLO`
- Production path in WSL: `/mnt/f/GoogleDrv/AI_codex/202604_YOLO`
- Production path in Windows: `F:\GoogleDrv\AI_codex\202604_YOLO`
- Service name in WSL: `yolo-webui.service`
- Internal port: `8010`

## What This Project Does

- Serves a browser UI at `/yolo`.
- Runs YOLO inference through Ultralytics and PyTorch.
- Accepts uploaded images and videos.
- Accepts remote image/video URLs.
- Resolves YouTube streams through `yt-dlp`.
- Supports webcam frame detection from the browser.
- Exposes GPU/model health data for operational checks.

## Main Files

| Path | Purpose |
| --- | --- |
| `app/main.py` | FastAPI app, API routes, inference service, runtime file handling. |
| `static/yolo.html` | Main WebUI page. |
| `static/yolo-page.js` | Browser-side UI logic and API calls. |
| `static/feature-pages.css` | WebUI styling. |
| `run_webui.py` | Uvicorn entrypoint; reads `WEBUI_HOST` and `WEBUI_PORT`. |
| `requirements.txt` | Python dependencies except the environment-specific PyTorch install. |
| `scripts/start_yolo_webui_wsl.ps1` | Windows helper to start/stop the app in WSL. |
| `scripts/wsl/install_yolo_systemd_service.sh` | Installs `yolo-webui.service` in WSL. |
| `scripts/deploy_yolo_webui.ps1` | Fetches/pulls Git updates and restarts/starts the WSL service. |
| `scripts/install_yolo_autodeploy_task.ps1` | Installs a Windows scheduled task for periodic deploy checks. |
| `runtime/` | Uploads, downloads, and generated result files. Gitignored. |

## API Summary

| Method | Path | Purpose |
| --- | --- | --- |
| `GET` | `/` | Redirects to `/yolo`. |
| `GET` | `/yolo` | Serves the WebUI. |
| `GET` | `/api/health` | Reports service health, CUDA state, GPU name, and loaded models. |
| `GET` | `/api/models` | Lists available YOLO model files. |
| `POST` | `/api/yolo` | Runs detection on a base64 image frame. |
| `POST` | `/api/yolo/upload` | Runs detection on an uploaded image/video. |
| `POST` | `/api/yolo/source` | Runs detection on a remote media URL. |
| `POST` | `/api/yolo/source/jobs` | Starts an async remote-source job. |
| `GET` | `/api/yolo/source/jobs/{job_id}` | Reads async job status/result. |
| `POST` | `/api/youtube/resolve` | Resolves a YouTube URL to a playable stream. |

## Hardware Requirements

See [docs/HARDWARE.md](docs/HARDWARE.md) for details.

Practical production target:

- NVIDIA GPU with CUDA support.
- 8 GB VRAM minimum for light usage.
- 16 GB VRAM recommended for `yolov8x.pt`, video jobs, and smoother concurrent use.
- 16 GB system RAM minimum; 32 GB recommended.
- SSD storage for WSL VHDX, model files, uploads, and generated results.

Current known production health returned by `/api/health`:

```json
{
  "cuda_available": true,
  "cuda_device": "NVIDIA GeForce RTX 5080",
  "gpu_memory_total_gb": 15.92,
  "default_yolo_model": "yolov8x.pt"
}
```

## Setup

Detailed setup instructions are in [docs/DEPLOYMENT.md](docs/DEPLOYMENT.md).

Minimal local setup:

```bash
python -m venv .venv
source .venv/bin/activate
pip install --upgrade pip
```

Install PyTorch for your CUDA/CPU environment first:

- <https://pytorch.org/get-started/locally/>

Then install app dependencies:

```bash
pip install -r requirements.txt
```

Prepare at least one YOLO model in the repo root, for example:

```text
yolov8x.pt
```

Run locally:

```bash
WEBUI_HOST=0.0.0.0 WEBUI_PORT=8000 python run_webui.py
```

Open:

```text
http://127.0.0.1:8000/yolo
```

## WSL Production Run

Install or refresh the WSL systemd service:

```powershell
wsl -d YOLO -u root -- bash -lc "cd /mnt/f/GoogleDrv/AI_codex/202604_YOLO && bash scripts/wsl/install_yolo_systemd_service.sh"
```

Check service health:

```powershell
wsl -d YOLO -- systemctl status yolo-webui.service --no-pager -l
wsl -d YOLO -- curl -sS --max-time 8 http://127.0.0.1:8010/api/health
```

Restart service:

```powershell
wsl -d YOLO -u root -- systemctl restart yolo-webui.service
```

## Auto Deploy

Install the scheduled task:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\install_yolo_autodeploy_task.ps1
```

The task runs every 5 minutes by default. It:

1. Fetches `origin/master`.
2. Aborts if the working tree is dirty.
3. Pulls with `--ff-only` when new commits exist.
4. Restarts `yolo-webui.service` after updates.
5. Verifies `/api/health`.

## WSL Keepalive

The service depends on the `YOLO` WSL distribution staying alive. On the production Windows host this is handled by a separate all-WSL guard:

```text
Task Scheduler: WSL-All-Guard
Script: E:\codex\watch-all-wsl.ps1
```

That guard is outside this repo. Do not replace it with a YOLO-only keepalive task unless the host operations docs are updated.

## Models And Runtime Files

The UI checks for these model names:

- `yolo26n.pt`
- `yolov8x.pt`

Model and output files can be large. `.gitignore` excludes new model/runtime artifacts:

- `runtime/`
- `models/`
- `*.pt`
- `*.pth`
- `*.onnx`
- `*.engine`
- common video formats

Note: `yolov8x.pt` may already exist in this checkout for production compatibility. Avoid adding more model binaries to git unless deliberately approved.

## For AI Agents

Read [docs/AI_HANDOFF.md](docs/AI_HANDOFF.md) before changing this project. It explains the production assumptions, what not to break, and the fast verification path for future AI/coding agents.
