#!/bin/bash
set -euo pipefail

dnf update -y
dnf install -y python3

app_dir="/opt/terraform-modular-app"
mkdir -p "${app_dir}"
python3 -m venv "${app_dir}/venv"
"${app_dir}/venv/bin/pip" install flask

cat > "${app_dir}/app.py" <<'PYTHON'
from flask import Flask

app = Flask(__name__)


@app.route("/")
def home():
    return "Terraform Modular Project Running"


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
PYTHON

if ! id terraform-app >/dev/null 2>&1; then
    useradd --system --home-dir "${app_dir}" --shell /sbin/nologin terraform-app
fi

chown -R terraform-app:terraform-app "${app_dir}"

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
Restart=on-failure
RestartSec=5

[Install]
WantedBy=multi-user.target
SERVICE

systemctl daemon-reload
systemctl enable --now terraform-modular-app.service
