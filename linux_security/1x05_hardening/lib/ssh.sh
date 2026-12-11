#!/bin/bash

if [ "$EUID" -ne 0 ]; then
    echo "Error: Root privileges required." >&2
    exit 1
fi

configure_ssh() {
    log INFO "Configuring SSH security"

    sed -i '/^[[:space:]#]*Port[[:space:]]/d' "$SSHD_CONF" || return 1
    sed -i '/^[[:space:]#]*PasswordAuthentication[[:space:]]/d' "$SSHD_CONF" || return 1
    sed -i '/^[[:space:]#]*PubkeyAuthentication[[:space:]]/d' "$SSHD_CONF" || return 1
    sed -i '/^[[:space:]#]*PermitRootLogin[[:space:]]/d' "$SSHD_CONF" || return 1

    sed -i "1i Port $SSH_PORT\nPasswordAuthentication no\nPubkeyAuthentication yes\nPermitRootLogin no" "$SSHD_CONF" || return 1

    sshd -t || return 1

    log INFO "SSH configured on port $SSH_PORT."
    log INFO "SSH password authentication disabled in configuration"
    log INFO "SSH public key authentication enabled in configuration"
    log INFO "SSH root login disabled in configuration"
}
