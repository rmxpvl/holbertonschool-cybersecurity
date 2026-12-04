#!/bin/bash
set -e

mkdir -p "$1"
chown root:"$2" "$1"
chmod 2770 "$1"

cat > /etc/logrotate.d/app <<CONFIG
$1/*.log {
    missingok
    notifempty
    create 0640 root $2
}
CONFIG
EOF
