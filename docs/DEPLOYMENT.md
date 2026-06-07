# Deployment

This guide describes how to build, run, and operate the YOLO WebUI service.

## Prerequisites

- Windows host with WSL2 enabled.
- Ubuntu-based WSL distribution named `YOLO` for the production setup.
- Python 3.12 tested in the current environment.
- NVIDIA driver available to WSL when GPU inference is required.
- Git installed on Windows and/or WSL.
- A YOLO model file such as `yolov8x.pt` in the project root.

## Clone

```bash
git clone https://github.com/youjunjer/202604-yolo-ai-service.git
cd 202604-yolo-ai-service
```

Production currently uses:

```text
F:\GoogleDrv\AI_codex\202604_YOLO
/mnt/f/GoogleDrv/AI_codex/202604_YOLO
```

## Python Environment

Create a virtual environment:

```bash
python -m venv .venv
source .venv/bin/activate
pip install --upgrade pip
```

Install PyTorch first for your CUDA version:

```bash
# Example only. Use the official selector for your driver/CUDA stack.
pip install torch torchvision --index-url https://download.pytorch.org/whl/cu121
```

Then install project dependencies:

```bash
pip install -r requirements.txt
```

Production currently uses:

```text
/root/yolo26/.venv/bin/python
```

## Model Files

Place model files in the project root:

```text
yolov8x.pt
yolo26n.pt
```

The app checks these names when building the model dropdown. New model binaries are gitignored by default.

## Local Run

```bash
WEBUI_HOST=0.0.0.0 WEBUI_PORT=8000 python run_webui.py
```

Open:

```text
http://127.0.0.1:8000/yolo
```

Health check:

```bash
curl -sS http://127.0.0.1:8000/api/health
```

## WSL Systemd Service

Install the production-style service:

```powershell
wsl -d YOLO -u root -- bash -lc "cd /mnt/f/GoogleDrv/AI_codex/202604_YOLO && bash scripts/wsl/install_yolo_systemd_service.sh"
```

The installer creates:

```text
/etc/systemd/system/yolo-webui.service
```

The service runs:

```text
/root/yolo26/.venv/bin/python /mnt/f/GoogleDrv/AI_codex/202604_YOLO/run_webui.py
```

with:

```text
WEBUI_HOST=0.0.0.0
WEBUI_PORT=8010
```

Check status:

```powershell
wsl -d YOLO -- systemctl status yolo-webui.service --no-pager -l
wsl -d YOLO -- curl -sS --max-time 8 http://127.0.0.1:8010/api/health
```

Restart:

```powershell
wsl -d YOLO -u root -- systemctl restart yolo-webui.service
```

Stop:

```powershell
wsl -d YOLO -u root -- systemctl stop yolo-webui.service
```

## Windows Start Helper

From the project root in Windows PowerShell:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\start_yolo_webui_wsl.ps1
```

Stop:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\start_yolo_webui_wsl.ps1 -Stop
```

## Auto Deploy Task

Install:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\install_yolo_autodeploy_task.ps1
```

Default task:

```text
YOLO-WebUI-AutoDeploy
```

Default interval:

```text
5 minutes
```

Manual deploy check:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\deploy_yolo_webui.ps1
```

Deploy behavior:

- `git fetch origin --prune`
- aborts if the working tree is dirty
- `git pull --ff-only origin master` when needed
- restarts `yolo-webui.service` after new commits
- checks `http://127.0.0.1:8010/api/health`

## Public Reverse Proxy

The public URL is expected to be handled outside this repo:

```text
https://yolo.mqttgo.io/yolo
```

The current host uses Caddy and forwards traffic to the YOLO backend on port `8010`. If public access returns Caddy `502`, verify WSL and the backend first before changing Caddy.

## Troubleshooting

### Public URL Returns 502

```powershell
wsl --list --verbose
Get-ScheduledTask -TaskName "WSL-All-Guard"
Start-ScheduledTask -TaskName "WSL-All-Guard"
wsl -d YOLO -- systemctl status yolo-webui.service --no-pager -l
wsl -d YOLO -- ss -ltnp
wsl -d YOLO -- curl -sS --max-time 8 http://127.0.0.1:8010/api/health
```

If the service is active but `8010` is not listening, wait up to 60 seconds for model/app startup before restarting.

### CUDA Not Available

Check:

```bash
python - <<'PY'
import torch
print(torch.cuda.is_available())
print(torch.cuda.get_device_name(0) if torch.cuda.is_available() else None)
PY
```

Then reinstall PyTorch with the correct CUDA wheel for the host driver.

### Dirty Working Tree Blocks Deploy

```powershell
git status --short
```

Commit, stash, or intentionally discard local changes before running auto deploy.
