#!/bin/bash

CONFIG="$1"
sed -i 's/^#\?PermitRootLogin.*/PermitRootLogin no/' "$CONFIG"
sed -i 's/^#\?PasswordAuthentication.*/PasswordAuthentication no/' "$CONFIG"
sed -i 's/^#\?PubkeyAuthentication.*/PubkeyAuthentication yes/' "$CONFIG"

if sshd -t -f "$CONFIG"; then
    service ssh reload
else
    echo "SSH configuration error"
    exit 1
fi
