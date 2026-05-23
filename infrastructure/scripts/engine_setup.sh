#!/bin/bash
# 1. Install Dependencies
curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
apt-get install -y nodejs git

curl -fsSL https://install.iii.dev/iii/main/install.sh | sh

# 2. Fetch the Code
git clone https://github.com/harii55/quickstart.git /opt/quickstart

# 3. Create the Service
cat << 'INNER_EOF' > /etc/systemd/system/iii-engine.service
[Unit]
Description=iii Orchestration Engine
After=network.target

[Service]
Type=simple
User=root
WorkingDirectory=/opt/quickstart
ExecStart=/usr/bin/iii --config config.yaml --host 0.0.0.0
Restart=always

[Install]
WantedBy=multi-user.target
INNER_EOF

systemctl daemon-reload
# 4. Enable and Start the Service immediately
systemctl enable --now iii-engine.service
