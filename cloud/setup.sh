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

# 3. Global Claude Code instructions, the same file the Macs link (see claude/global.md).
rules_url=https://raw.githubusercontent.com/rckgomz/bootstrap-machine/main/claude/global.md
mkdir -p "$HOME/.claude"
if curl -fsSL --max-time 10 "$rules_url" -o /tmp/claude-global.md; then
  mv /tmp/claude-global.md "$HOME/.claude/CLAUDE.md"
else
  echo "could not fetch the global Claude instructions" >&2
fi

# 4. CLI tools Claude uses that the cloud image lacks (rg, jq, yq and gh are already there).
# Ubuntu names fd "fdfind", so link it. A failure only warns.
if apt-get update -qq && DEBIAN_FRONTEND=noninteractive apt-get install -y -qq fd-find fzf shellcheck shfmt >/dev/null; then
  ln -sf "$(command -v fdfind)" /usr/local/bin/fd
else
  echo "could not install the CLI tools with apt" >&2
fi

# 5. Install each cloned project's tools and [bootstrap.packages] (apt in cloud) from its mise.toml.
for dir in "$PWD" /home/user/*/; do
  if [ -f "$dir/mise.toml" ] || [ -f "$dir/.mise.toml" ]; then
    (cd "$dir" && mise trust --yes && mise install --yes && mise bootstrap packages apply --yes) || echo "mise install failed in $dir" >&2
  fi
done
