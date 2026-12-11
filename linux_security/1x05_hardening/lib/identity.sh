#!/bin/bash

if [ "$EUID" -ne 0 ]; then
    echo "Error: Root privileges required." >&2
    exit 1
fi

configure_password_policy() {
    log "Configuring password policy"

    sed -i '/^[[:space:]#]*PASS_MAX_DAYS[[:space:]]/d' "$LOGIN_DEFS" || return 1
    echo "PASS_MAX_DAYS $PASS_MAX_DAYS" >> "$LOGIN_DEFS" || return 1

    cat > "$PWQUALITY_CONF" << EOF
minlen = $PASS_MIN_LEN
ucredit = -1
lcredit = -1
dcredit = -1
ocredit = -1
EOF

    log "Password policy configured"
}

configure_account_lockout() {
    log "Configuring account lockout policy"

    sed -i '/^[[:space:]#]*deny[[:space:]]*=/d' "$FAILLOCK_CONF" || return 1
    echo "deny = $FAIL_LOCK_ATTEMPTS" >> "$FAILLOCK_CONF" || return 1

    if ! grep -q 'pam_faillock.so' "$PAM_AUTH"; then
        sed -i '/^auth.*pam_unix.so/i auth required pam_faillock.so preauth silent' "$PAM_AUTH" || return 1

        sed -i '/^auth.*pam_unix.so/s/success=1/success=2/' "$PAM_AUTH" || return 1

        sed -i '/^auth.*pam_unix.so/a auth [default=die] pam_faillock.so authfail' "$PAM_AUTH" || return 1
    fi

    if ! grep -q 'pam_faillock.so' "$PAM_ACCOUNT"; then
        echo "account required pam_faillock.so" >> "$PAM_ACCOUNT" || return 1
    fi

    log "Account lockout policy configured"
}

remove_unauthorized_users() {
    log "Checking unauthorized users"

    for user in $(awk -F: '$3 > 1000 && $3 != 65534 {print $1}' /etc/passwd); do

        groups=$(id -nG "$user") || return 1

        if ! echo "$groups" | grep -qwE 'sudo|wheel'; then
            log "Removing unauthorized user: $user"
            userdel "$user" || return 1
        fi

    done

    log "User verification completed"
}

configure_password_aging() {
    log "Configuring password expiration"

    for user in $(awk -F: '$3 >= 1000 && $3 < 65534 {print $1}' /etc/passwd); do
        chage -M "$PASS_MAX_DAYS" "$user" || return 1
        log "Password expiration configured for $user"
    done
}