#!/bin/sh
# headersHelper for Claude Code HTTP MCP servers: prints the server's auth headers as JSON.
# Values come from fnox (global ~/.config/fnox/config.toml -> 1Password vault "Dev") at
# connection time, so no key is ever written to ~/.claude.json.
# Claude Code sets CLAUDE_CODE_MCP_SERVER_NAME for each connection.
set -eu

# The desktop app does not start from a login shell: put mise shims (fnox) and Homebrew (op)
# on PATH ourselves.
PATH="${MISE_DATA_DIR:-$HOME/.local/share/mise}/shims:$HOME/.local/bin:/opt/homebrew/bin:$PATH"
export PATH

secret() { fnox get "$1" | tr -d '\n'; }

case "${CLAUDE_CODE_MCP_SERVER_NAME:-}" in
  stitch) printf '{"X-Goog-Api-Key":"%s"}\n' "$(secret STITCH_API_KEY)" ;;
  render) printf '{"Authorization":"Bearer %s"}\n' "$(secret RENDER_API_KEY)" ;;
  *) echo '{}' ;;
esac
