#!/bin/bash

if [ "$EUID" -ne 0 ]; then
    echo "Error: Root privileges required." >&2
    exit 1
fi

configure_ssh() {
    log "Configuring SSH security"

    sed -i '/^[[:space:]#]*PasswordAuthentication[[:space:]]/d' "$SSHD_CONF" || return 1
    sed -i '/^[[:space:]#]*PubkeyAuthentication[[:space:]]/d' "$SSHD_CONF" || return 1
    sed -i '/^[[:space:]#]*PermitRootLogin[[:space:]]/d' "$SSHD_CONF" || return 1

    sed -i '1i PasswordAuthentication no\nPubkeyAuthentication yes\nPermitRootLogin no' "$SSHD_CONF" || return 1
    sshd -t || return 1
    log "SSH security configured successfully"
    return 0
}