#!/bin/bash

if [ "$EUID" -ne 0 ]; then
    echo "Error: Root privileges required." >&2
    exit 1
fi

package_installed() {
    dpkg-query -W -f='${Status}' "$1" 2>/dev/null |
        grep -qx "install ok installed"
}

update_system() {
    log INFO "Updating system packages"

    if ! apt-get update; then
        log WARN "Package repository update failed"
        return 0
    fi

    if ! DEBIAN_FRONTEND=noninteractive apt-get upgrade -y; then
        log WARN "Package upgrade failed or restricted by environment"
        return 0
    fi

    log INFO "System packages updated successfully"
    return 0
}

remove_forbidden_packages() {
    local package
    local removed=()

    for package in "${FORBIDDEN_PACKAGES[@]}"; do
        if package_installed "$package"; then
            apt-get remove -y "$package" || return 1

            if package_installed "$package"; then
                return 1
            fi

            removed+=("$package")
            log INFO "Removed package: $package"
        fi
    done

    log INFO "${#removed[@]} forbidden packages removed: ${removed[*]}"
}

install_security_packages() {
    local package
    local installed=()

    for package in "${REQUIRED_PACKAGES[@]}"; do
        if ! package_installed "$package"; then
            DEBIAN_FRONTEND=noninteractive apt-get install -y "$package" ||
                return 1

            package_installed "$package" || return 1

            installed+=("$package")
            log INFO "Installed package: $package"
        fi
    done

    log INFO "${#installed[@]} security packages installed: ${installed[*]}"
}
