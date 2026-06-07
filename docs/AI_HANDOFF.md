# AI Handoff

This document is written for future AI agents and automation tools that read this repository without the surrounding chat history.

## Project Identity

- Repo: `youjunjer/202604-yolo-ai-service`
- Production URL: `https://yolo.mqttgo.io/yolo`
- Production Windows host: `S30-5080`
- Production WSL distribution: `YOLO`
- Production repo path in WSL: `/mnt/f/GoogleDrv/AI_codex/202604_YOLO`
- Production repo path in Windows: `F:\GoogleDrv\AI_codex\202604_YOLO`
- WSL service: `yolo-webui.service`
- Internal app port: `8010`

## Architecture

```text
Browser
  -> https://yolo.mqttgo.io
  -> Caddy reverse proxy in WSL
  -> YOLO FastAPI app on port 8010
  -> Ultralytics / PyTorch / CUDA
```

The FastAPI app serves both the WebUI and JSON APIs. Runtime uploads and inference outputs are stored under `runtime/`.

## Current Production Assumptions

- `YOLO` is a WSL2 distribution.
- The app is run by `systemd` as `yolo-webui.service`.
- The service uses `/root/yolo26/.venv/bin/python`.
- The production host has CUDA available.
- The all-WSL keepalive is not in this repo:

```text
Task Scheduler: WSL-All-Guard
Script: E:\codex\watch-all-wsl.ps1
```

Do not create a second YOLO-only keepalive task unless explicitly requested. The correct host-level mechanism is `WSL-All-Guard`.

## Safe Verification

Run these commands from Windows PowerShell on the host:

```powershell
wsl --list --verbose
wsl -d YOLO -- systemctl is-active yolo-webui.service
wsl -d YOLO -- ss -ltnp
wsl -d YOLO -- curl -sS --max-time 8 http://127.0.0.1:8010/api/health
curl.exe -L --max-time 15 https://yolo.mqttgo.io/
```

Healthy signs:

- `YOLO` is `Running`.
- `yolo-webui.service` is `active`.
- `0.0.0.0:8010` is listening.
- `/api/health` returns `"ok": true`.
- `https://yolo.mqttgo.io/` redirects to `/yolo` and returns HTTP `200`.

## Common Failure

If `https://yolo.mqttgo.io/` returns Caddy `502`:

1. Check whether WSL is still running:

```powershell
wsl --list --verbose
```

2. Start the existing all-WSL guard if needed:

```powershell
Start-ScheduledTask -TaskName "WSL-All-Guard"
Get-ScheduledTask -TaskName "WSL-All-Guard"
Get-Content "E:\codex\watch-all-wsl.log" -Tail 50
```

3. Check YOLO service:

```powershell
wsl -d YOLO -- systemctl status yolo-webui.service --no-pager -l
wsl -d YOLO -u root -- systemctl restart yolo-webui.service
```

4. Wait up to 60 seconds. The Python app can take time to load before port `8010` listens.

## What Not To Do

- Do not run `wsl --unregister YOLO` unless a verified export exists and the user explicitly approves deletion.
- Do not manually move the WSL VHDX or repo path.
- Do not commit generated runtime uploads/results.
- Do not add new model binaries to git unless explicitly approved.
- Do not replace `WSL-All-Guard` with a YOLO-only task without updating host handoff docs.
- Do not assume `HEAD /yolo` is supported. The app may return `405` for HEAD while normal browser `GET /yolo` works.

## Deploy Flow

Preferred production update path:

```powershell
cd F:\GoogleDrv\AI_codex\202604_YOLO
git pull --ff-only origin master
powershell -ExecutionPolicy Bypass -File .\scripts\deploy_yolo_webui.ps1
```

The deploy script refuses dirty working trees and verifies health after deploy.

## Documentation Map

- `README.md`: human overview and quick start.
- `docs/DEPLOYMENT.md`: setup, service install, deploy, and recovery.
- `docs/HARDWARE.md`: hardware and runtime requirements.
- `docs/AI_HANDOFF.md`: this file, for future AI agents.
