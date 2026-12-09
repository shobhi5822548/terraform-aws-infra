#!/bin/bash
set -euo pipefail

dnf update -y
dnf install -y python3

app_dir="/opt/terraform-modular-app"
mkdir -p "$app_dir"
python3 -m venv "$app_dir/venv"
"$app_dir/venv/bin/pip" install flask redis

cat > "$app_dir/app.py" <<'PYTHON'
import os

from flask import Flask
import redis

app = Flask(__name__)
redis_endpoint = os.getenv("REDIS_ENDPOINT", "")
rds_endpoint = os.getenv("RDS_ENDPOINT", "")


@app.route("/")
def home():
    if redis_endpoint:
        try:
            cache = redis.Redis(host=redis_endpoint, port=6379, decode_responses=True)
            visits = cache.incr("terraform-modular-visits")
            return f"Terraform Modular Project Running - Redis visits: {visits}"
        except Exception as exc:
            return f"Terraform Modular Project Running - Redis unavailable: {exc}", 503

    return "Terraform Modular Project Running"


@app.route("/health")
def health():
    redis_status = "not configured"
    if redis_endpoint:
        try:
            cache = redis.Redis(host=redis_endpoint, port=6379, decode_responses=True)
            cache.ping()
            redis_status = "connected"
        except Exception as exc:
            redis_status = f"unavailable: {exc}"

    rds_status = rds_endpoint if rds_endpoint else "not configured"
    return {
        "app": "running",
        "redis": redis_status,
        "rds_endpoint": rds_status,
    }


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
PYTHON

if ! id terraform-app >/dev/null 2>&1; then
    useradd --system --home-dir "$app_dir" --shell /sbin/nologin terraform-app
fi

chown -R terraform-app:terraform-app "$app_dir"

cat > /etc/systemd/system/terraform-modular-app.service <<'SERVICE'
[Unit]
Description=Terraform Modular Flask Application
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
User=terraform-app
WorkingDirectory=/opt/terraform-modular-app
ExecStart=/opt/terraform-modular-app/venv/bin/python /opt/terraform-modular-app/app.py
Environment="REDIS_ENDPOINT=${redis_endpoint}"
Environment="RDS_ENDPOINT=${rds_endpoint}"
Restart=on-failure
RestartSec=5

[Install]
WantedBy=multi-user.target
SERVICE

systemctl daemon-reload
systemctl enable --now terraform-modular-app.service
