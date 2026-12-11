#!/bin/bash

if [ "$EUID" -ne 0 ]; then
    echo "Error: This script must be run as root." >&2
    exit 1
fi

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)" || exit 1

source "$BASE_DIR/config/harden.cfg" || exit 1

log() {
    local timestamp
    timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo "[$timestamp] $*" >> "$LOG_FILE"
}

log "Hardening framework initialized"

for module in network ssh identity system; do
    source "$BASE_DIR/lib/$module.sh" || {
        log "ERROR: Failed to load $module.sh"
        exit 1
    }
done

run_task() {
    if ! "$@"; then
        log "ERROR: $* failed"
        echo "Error: $* failed" >&2
        exit 1
    fi
}
log "Starting system hardening"

# Network hardening
run_task configure_firewall
run_task configure_kernel

# System hardening
run_task update_system
run_task remove_forbidden_packages
run_task install_security_packages

# SSH hardening
run_task configure_ssh

# Identity hardening
run_task configure_password_policy
run_task configure_account_lockout
run_task remove_unauthorized_users
run_task configure_password_aging
run_task lock_root_account

log "System hardening completed successfully"
