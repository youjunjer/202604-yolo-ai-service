#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="${1:-/mnt/f/GoogleDrv/AI_codex/202604_YOLO}"
VENV_PYTHON="${VENV_PYTHON:-/root/yolo26/.venv/bin/python}"
PORT="${WEBUI_PORT:-8010}"
UNIT_PATH="/etc/systemd/system/yolo-webui.service"

cat >"$UNIT_PATH" <<EOF
[Unit]
Description=YOLO WebUI FastAPI service
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
WorkingDirectory=$PROJECT_DIR
Environment=WEBUI_HOST=0.0.0.0
Environment=WEBUI_PORT=$PORT
ExecStart=$VENV_PYTHON $PROJECT_DIR/run_webui.py
Restart=always
RestartSec=3
User=root

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable --now yolo-webui.service
systemctl restart yolo-webui.service
systemctl is-active --quiet yolo-webui.service
echo "Installed and started yolo-webui.service"
