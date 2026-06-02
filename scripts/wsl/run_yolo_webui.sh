#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="${1:-/mnt/f/GoogleDrv/AI_codex/202604_YOLO}"
VENV_PYTHON="${VENV_PYTHON:-/root/yolo26/.venv/bin/python}"
export WEBUI_HOST="${WEBUI_HOST:-0.0.0.0}"
export WEBUI_PORT="${WEBUI_PORT:-8000}"

cd "$PROJECT_DIR"
exec "$VENV_PYTHON" run_webui.py
