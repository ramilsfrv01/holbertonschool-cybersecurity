#!/bin/bash
set -uo pipefail

USER_NAME="${1:-}"

if [ -z "$USER_NAME" ]; then
    echo "Usage: $0 <username>" >&2
    exit 1
fi

AUDIT_CMD="/usr/local/bin/audit-read-secret"
SUDOERS_FILE="/etc/sudoers.d/audit-read-secret"

# Create the root-owned wrapper script that rejects any arguments
cat << 'EOF' | sudo tee "$AUDIT_CMD" > /dev/null
#!/bin/bash
if [ "$#" -ne 0 ]; then
    echo "Error: No arguments allowed." >&2
    exit 1
fi
exec /bin/cat /var/www/html/secret_config.php
EOF

sudo chown root:root "$AUDIT_CMD" || true
sudo chmod 755 "$AUDIT_CMD"

# Create a clean, minimal sudoers rule for the single wrapper command
printf '%s ALL=(root) NOPASSWD: %s\n' "$USER_NAME" "$AUDIT_CMD" | sudo tee "$SUDOERS_FILE" > /dev/null
sudo chown root:root "$SUDOERS_FILE" || true
sudo chmod 440 "$SUDOERS_FILE"
sudo visudo -cf "$SUDOERS_FILE"
