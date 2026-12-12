#!/usr/bin/env bash
# One-time box setup (run with sudo inside the instabox):
#   sudo bash /data/home/courierdesk/infra/box-setup.sh
#
# Installs:
# - courierdesk-stack.service   docker compose up at boot
# - courierdesk-keepalive.timer health ping every 25 min (in-box activity;
#                               the external watchdog in keepalive/ is the
#                               part that wakes a paused box)
# - courierdesk-backup.timer    nightly pg_dump at 02:15
set -euo pipefail

INFRA=/data/home/courierdesk/infra

cat > /etc/systemd/system/courierdesk-stack.service <<EOF
[Unit]
Description=CourierDesk cloud stack (Caddy + API + Postgres)
After=docker.service network.target
Requires=docker.service

[Service]
Type=oneshot
RemainAfterExit=yes
WorkingDirectory=$INFRA
ExecStart=/usr/bin/docker compose up -d
ExecStop=/usr/bin/docker compose down

[Install]
WantedBy=multi-user.target
EOF

cat > /etc/systemd/system/courierdesk-keepalive.service <<EOF
[Unit]
Description=CourierDesk API keepalive ping

[Service]
Type=oneshot
ExecStart=/usr/bin/curl -fsS --max-time 30 http://localhost:8080/healthz
EOF

cat > /etc/systemd/system/courierdesk-keepalive.timer <<EOF
[Unit]
Description=Ping the CourierDesk API every 25 minutes

[Timer]
OnBootSec=2min
OnUnitActiveSec=25min
AccuracySec=1min

[Install]
WantedBy=timers.target
EOF

cat > /etc/systemd/system/courierdesk-backup.service <<EOF
[Unit]
Description=CourierDesk nightly Postgres backup

[Service]
Type=oneshot
WorkingDirectory=$INFRA
ExecStart=$INFRA/backup.sh
EOF

cat > /etc/systemd/system/courierdesk-backup.timer <<EOF
[Unit]
Description=Nightly CourierDesk backup

[Timer]
OnCalendar=*-*-* 02:15:00
RandomizedDelaySec=10min
Persistent=true

[Install]
WantedBy=timers.target
EOF

systemctl daemon-reload
systemctl enable --now courierdesk-stack.service
systemctl enable --now courierdesk-keepalive.timer courierdesk-backup.timer
systemctl start courierdesk-keepalive.timer courierdesk-backup.timer
echo "courierdesk systemd units installed and enabled"
systemctl list-timers --all | grep courierdesk || true
