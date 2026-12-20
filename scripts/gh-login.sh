#!/bin/sh
# Point gh at the GH_TOKEN from 1Password (fnox -> vault "Dev"), stored in gh's keychain entry.
# Runs from the bootstrap `final` hook. Safe on a fresh Mac: before 1Password is signed in it
# skips with a note instead of failing, so the first `mb` never waits on a secret. Idempotent:
# when gh already holds the vault's token it does nothing.
set -u
unset GH_TOKEN GITHUB_TOKEN # gh refuses to store a token while these are set

if ! command -v gh >/dev/null 2>&1; then
  echo "gh-login: gh is not installed yet; skipping"
  exit 0
fi

token=$(mise exec -- fnox get GH_TOKEN 2>/dev/null | tr -d '\n') || token=""
if [ -z "$token" ]; then
  echo "gh-login: GH_TOKEN is not readable yet (sign in to 1Password, then run mb again); skipping"
  exit 0
fi

if [ "$(gh auth token --hostname github.com 2>/dev/null)" = "$token" ]; then
  echo "gh-login: gh already uses the GH_TOKEN from 1Password"
  exit 0
fi

printf '%s' "$token" | gh auth login --hostname github.com --with-token
gh config set git_protocol ssh --host github.com
echo "gh-login: gh now uses the GH_TOKEN from 1Password"
