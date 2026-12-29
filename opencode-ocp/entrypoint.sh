#!/bin/sh
set -eu

mkdir -p "$HOME/.ssh" "$HOME/workspace"

# The SSH key arrives as a world-readable secret volume (kubelet defaultMode).
# Copy it into $HOME with owner-only permissions; ssh refuses looser modes.
if [ -f /etc/opencode-secrets/GH_SSH_KEY_PRIVATE ]; then
  cp /etc/opencode-secrets/GH_SSH_KEY_PRIVATE "$HOME/.ssh/id_ed25519"
  chmod 600 "$HOME/.ssh/id_ed25519"
fi

cat > "$HOME/.ssh/config" <<EOF
Host github.com
  IdentityFile $HOME/.ssh/id_ed25519
  IdentitiesOnly yes
  StrictHostKeyChecking accept-new
  UserKnownHostsFile $HOME/.ssh/known_hosts
EOF
chmod 600 "$HOME/.ssh/config"

exec opencode serve --hostname 0.0.0.0 --port 4096
