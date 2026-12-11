#!/bin/bash

if [ "$EUID" -ne 0 ]; then
    echo "Error: Root privileges required." >&2
    exit 1
fi

update_system() {
    log "Updating system packages"

    apt-get update || return 1
    DEBIAN_FRONTEND=noninteractive apt-get upgrade -y || return 1

    log "System packages updated"
}

remove_forbidden_packages() {
    log "Removing forbidden packages"

    apt-get remove -y telnet ftp netcat-traditional

    log "Forbidden packages removed"
}

install_security_packages() {
    log "Installing security packages"

    DEBIAN_FRONTEND=noninteractive apt-get install -y "${REQUIRED_PACKAGES[@]}" || return 1

    log "Security packages installed"
}
