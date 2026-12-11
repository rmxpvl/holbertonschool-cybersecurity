#!/bin/bash

if [ "$EUID" -ne 0 ]; then
    echo "Error: Root privileges required." >&2
    exit 1
fi

configure_firewall() {
mkdir -p "$(dirname "$FIREWALL_RULES")" || return 1
    echo "DEFAULT_INPUT=$DEFAULT_INPUT" > "$FIREWALL_RULES"
    echo "DEFAULT_OUTPUT=$DEFAULT_OUTPUT" >> "$FIREWALL_RULES"
    echo "ALLOW_TCP=$SSH_PORT" >> "$FIREWALL_RULES"

if [ "$ALLOW_HTTP" = "true" ]; then
    echo "ALLOW_TCP=$HTTP_PORT" >> "$FIREWALL_RULES"
fi

if [ "$ALLOW_HTTPS" = "true" ]; then
    echo "ALLOW_TCP=$HTTPS_PORT" >> "$FIREWALL_RULES"
fi

    log "Firewall rules configured successfully"
    return 0
}

configure_kernel() {
    log "Configuring kernel security"

    sed -i '/^[[:space:]#]*net\.ipv4\.ip_forward[[:space:]]*=/d' "$SYSCTL_CONF" || return 1
    sed -i '/^[[:space:]#]*net\.ipv4\.icmp_echo_ignore_all[[:space:]]*=/d' "$SYSCTL_CONF" || return 1

    echo "net.ipv4.ip_forward=0" >> "$SYSCTL_CONF" || return 1
    echo "net.ipv4.icmp_echo_ignore_all=1" >> "$SYSCTL_CONF" || return 1

    log "Kernel security configured successfully"
    return 0
}
