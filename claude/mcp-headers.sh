#!/bin/sh
# headersHelper for Claude Code HTTP MCP servers: prints the server's auth headers as JSON,
# read from 1Password at connection time, so no key is ever written to ~/.claude.json.
# Claude Code sets CLAUDE_CODE_MCP_SERVER_NAME for each connection.
# Items live in the "Dev" vault (API Credential items, field "credential").
set -eu

# The desktop app does not start from a login shell, so find op without relying on PATH.
OP=$(command -v op 2>/dev/null || true)
[ -n "$OP" ] || OP=/opt/homebrew/bin/op

secret() { "$OP" read --no-newline "op://Dev/$1/credential"; }

case "${CLAUDE_CODE_MCP_SERVER_NAME:-}" in
  stitch) printf '{"X-Goog-Api-Key":"%s"}\n' "$(secret 'Stitch API key')" ;;
  render) printf '{"Authorization":"Bearer %s"}\n' "$(secret 'Render API key')" ;;
  *) echo '{}' ;;
esac
