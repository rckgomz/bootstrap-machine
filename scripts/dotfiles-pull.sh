#!/usr/bin/env bash
# Bring in the tracked dotfiles the other Mac pushed (Starship, zsh, Zed, ...). Runs before the
# dotfiles step of every `mise bootstrap` ([bootstrap.hooks.pre-dotfiles]) and before `mise dot apply`.
# Never fails the run: when it can't sync, it prints the fix and the bootstrap goes on.
set -uo pipefail

export PATH="$HOME/.local/bin:/opt/homebrew/bin:/usr/bin:/bin:$PATH"

say() { printf 'dotfiles-pull: %s\n' "$*"; }
# macOS has no `timeout`. The limit covers a 1Password prompt nobody answers.
limit() { local s=$1; shift; perl -e 'alarm shift; exec @ARGV or exit 127' "$s" "$@"; }

if ! limit 60 mise dot sync; then
  say "not synced. Unlock 1Password (its SSH agent signs for GitHub), then run: mise dot sync && mise dot pull"
  exit 0
fi
# Refuses to write over unsaved edits or conflicts, and saves a checkpoint first (undo: mise dot undo).
limit 60 mise dot pull --yes || say "incoming changes not applied. See: mise dot conflicts"
exit 0
