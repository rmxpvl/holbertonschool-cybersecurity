#!/bin/bash
set -e

if [ -z "$1" ]; then
    echo "Usage: $0 username" >&2
    exit 1
fi

cat > /usr/local/bin/audit-read-secret <<'WRAPPER'
#!/bin/bash
cat /var/www/html/secret_config.php
WRAPPER

chown root:root /usr/local/bin/audit-read-secret
echo "$1 ALL=(root) NOPASSWD: /usr/local/bin/audit-read-secret \"\"" > /etc/sudoers.d/audit-read-secret

printf '%s ALL=(root) NOPASSWD: /usr/local/bin/audit-read-secret ""\n' "$1" > /etc/sudoers.d/audit-read-secret

chmod 440 /etc/sudoers.d/audit-read-secret
visudo -cf /etc/sudoers.d/audit-read-secret
EOF
