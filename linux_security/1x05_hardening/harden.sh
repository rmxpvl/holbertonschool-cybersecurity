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