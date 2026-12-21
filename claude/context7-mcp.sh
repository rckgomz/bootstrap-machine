#!/bin/sh
# Context7 MCP with its API key from 1Password (fnox secret CONTEXT7_API_KEY, vault "Dev").
# The key is read when a client connects and is never written to disk or to a config file.
#
#   context7-mcp.sh headers   Claude Code headersHelper (~/.claude.json, from claude/claude.json):
#                             prints {"Authorization":"Bearer <key>"} for the hosted server.
#   context7-mcp.sh stdio     Claude desktop app (chat and Cowork, from claude/desktop.json):
#                             runs the local stdio server with CONTEXT7_API_KEY in its env only.
#
# The desktop app starts this with a bare PATH, so put mise's bin and the brew prefix (`op`,
# which fnox calls) on it. fnox's daemon caches the value, so 1Password asks for Touch ID only
# now and then. Claude Code gives a headersHelper 10 seconds: if a Touch ID prompt takes longer,
# reconnect from /mcp.
set -eu

PATH="$HOME/.local/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"
export PATH

# Pinned so a new npm release never runs unreviewed; bump by hand.
CONTEXT7_MCP_VERSION="4.9.15"

key() {
  mise exec -- fnox --non-interactive get CONTEXT7_API_KEY
}

case "${1:-}" in
  headers)
    k=$(key)
    printf '{"Authorization":"Bearer %s"}\n' "$k"
    ;;
  stdio)
    CONTEXT7_API_KEY=$(key)
    export CONTEXT7_API_KEY
    exec mise exec -- npx -y "@upstash/context7-mcp@${CONTEXT7_MCP_VERSION}"
    ;;
  *)
    echo "usage: $0 headers|stdio" >&2
    exit 2
    ;;
esac
