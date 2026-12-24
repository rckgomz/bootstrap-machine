#!/usr/bin/env bash
# Claude Cloud environment setup. Put this one line in the environment's "Setup script" field, so
# changes here need no re-paste (they apply when the environment's cache is rebuilt):
#   bash -c "$(curl -fsSL https://raw.githubusercontent.com/rckgomz/bootstrap-machine/main/cloud/setup.sh)"
# It runs the same `mise bootstrap` as the Macs; on Linux that loads config.toml + config.linux.toml.
set -euo pipefail
export PATH="$HOME/.local/bin:$PATH"

# 1. Install mise. mise.run may not be on the network allowlist; npm is.
if ! command -v mise >/dev/null 2>&1; then
  if curl -fsSL --max-time 10 https://mise.run -o /tmp/mise-install.sh 2>/dev/null; then
    sh /tmp/mise-install.sh
  else
    npm install -g @jdxcode/mise
  fi
fi

# 2. Activate mise for later shells (bash in cloud).
grep -q 'mise activate bash' "$HOME/.bashrc" 2>/dev/null || \
  echo 'eval "$(mise activate bash)"' >> "$HOME/.bashrc"

# 3. Adopt this repo as the global config and bootstrap: CLI tools and Claude's global instructions.
# A failure only warns, so the session still starts.
mise bootstrap --adopt https://github.com/rckgomz/bootstrap-machine.git --update --yes || \
  echo "mise bootstrap failed" >&2

# 4. Install each cloned project's tools and [bootstrap.packages] (apt in cloud) from its mise.toml.
for dir in "$PWD" /home/user/*/; do
  if [ -f "$dir/mise.toml" ] || [ -f "$dir/.mise.toml" ]; then
    (cd "$dir" && mise trust --yes && mise install --yes && mise bootstrap packages apply --yes) || echo "mise install failed in $dir" >&2
  fi
done
