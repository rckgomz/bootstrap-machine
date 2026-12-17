#!/usr/bin/env bash
# Claude Cloud environment setup script.
# Paste into the environment's "Setup script" field (or curl it from raw.githubusercontent.com).
# Cloud envs do NOT adopt the global config: each project's mise.toml declares its tools.
set -euo pipefail

# 1. Install mise. mise.run may not be on the network allowlist; npm is.
if ! command -v mise >/dev/null 2>&1; then
  if curl -fsSL --max-time 10 https://mise.run -o /tmp/mise-install.sh 2>/dev/null; then
    sh /tmp/mise-install.sh
    export PATH="$HOME/.local/bin:$PATH"
  else
    npm install -g @jdxcode/mise
  fi
fi

# 2. Activate mise for later shells (bash in cloud).
grep -q 'mise activate bash' "$HOME/.bashrc" 2>/dev/null || \
  echo 'eval "$(mise activate bash)"' >> "$HOME/.bashrc"

# 3. Install each cloned project's tools and [bootstrap.packages] (apt in cloud) from its mise.toml.
for dir in "$PWD" /home/user/*/; do
  if [ -f "$dir/mise.toml" ] || [ -f "$dir/.mise.toml" ]; then
    (cd "$dir" && mise trust --yes && mise install --yes && mise bootstrap packages apply --yes) || echo "mise install failed in $dir" >&2
  fi
done
