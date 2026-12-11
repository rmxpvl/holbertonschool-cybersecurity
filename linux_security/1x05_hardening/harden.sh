#!/bin/bash

if [ "$EUID" -ne 0 ]; then
    echo "Error: This script must be run as root." >&2
    exit 1
fi

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)" || exit 1

source "$BASE_DIR/config/harden.cfg" || exit 1

REPORT_FILE="$PWD/audit_report.txt"
WARN_COUNT=0
ERROR_COUNT=0

cat > "$REPORT_FILE" << REPORT
===============================================
 HARDENING AUDIT REPORT - $(date '+%Y-%m-%d %H:%M:%S')
===============================================

REPORT

log() {
    local level="INFO"
    local timestamp

    case "$1" in
        INFO|WARN|ERROR)
            level="$1"
            shift
            ;;
    esac

    if [ "$level" = "WARN" ]; then
        WARN_COUNT=$((WARN_COUNT + 1))
    elif [ "$level" = "ERROR" ]; then
        ERROR_COUNT=$((ERROR_COUNT + 1))
    fi

    timestamp=$(date '+%Y-%m-%d %H:%M:%S')

    echo "[$timestamp] [$level] $*" >> "$LOG_FILE"
    echo "[$level] $*" >> "$REPORT_FILE"
}

finalize_report() {
    local status=$?
    local compliance

    if [ "$status" -ne 0 ] || [ "$ERROR_COUNT" -gt 0 ]; then
        compliance="FAIL"
        log ERROR "Hardening procedure failed."
    elif [ "$WARN_COUNT" -gt 0 ]; then
        compliance="PARTIAL"
        log INFO "Hardening completed with warnings."
    else
        compliance="PASS"
        log INFO "All hardening operations completed successfully."
    fi

    cat >> "$REPORT_FILE" << REPORT

Warnings: $WARN_COUNT
Errors: $ERROR_COUNT

===============================================
 COMPLIANCE STATUS: $compliance
===============================================
REPORT

    echo "Audit report generated: $REPORT_FILE"
}

trap finalize_report EXIT

log INFO "Hardening framework initialized"

for module in network ssh identity system; do
    source "$BASE_DIR/lib/$module.sh" || {
        log ERROR "Failed to load $module.sh"
        exit 1
    }
done

run_task() {
    if ! "$@"; then
        log ERROR "$* failed"
        echo "Error: $* failed" >&2
        exit 1
    fi
}

log INFO "Starting system hardening"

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

log INFO "All hardening tasks completed"
