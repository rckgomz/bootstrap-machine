# shellcheck shell=bash
# Shared helpers for the scaffold:* tasks. Not executable, so mise does not list it as a task;
# each task sources it with: source "$MISE_TASK_DIR/_lib.sh"
#
# Every scaffold gives a project the same layout:
#   mise.toml   tools pinned to exact versions, plus the standard tasks below
#   .gitignore  build output, deps, mise.local.toml
#   git repo    on branch main (skipped inside an existing repo)
# Standard tasks: install (i), dev (d), test (t), lint (l), fmt (f), build (b), check (c = lint + test)
# Re-running a scaffold is safe: it skips files and tasks that already exist.
set -euo pipefail

declare -A SCAFFOLD_ALIAS=([install]=i [dev]=d [test]=t [lint]=l [fmt]=f [build]=b [check]=c)
declare -A SCAFFOLD_DESC=(
  [install]="Install locked dependencies (run after cloning)"
  [dev]="Run the app for development"
  [test]="Run the tests"
  [lint]="Run linters and static checks"
  [fmt]="Format the code"
  [build]="Build the app"
  [check]="Lint and test (run before committing)"
)

# scaffold_init [dir]: enter the project (creating [dir] if given), start mise.toml and git.
scaffold_init() {
  if [[ -n "${1:-}" ]]; then mkdir -p "$1" && cd "$1"; fi
  PROJECT_NAME="$(basename "$PWD")"
  # A mise.toml here makes `mise use` and `mise tasks add` write to this project, never a parent config.
  [[ -f mise.toml ]] || : >mise.toml
  mise trust --quiet mise.toml
  git rev-parse --is-inside-work-tree >/dev/null 2>&1 || git init --quiet --initial-branch=main
  echo "scaffold: $PROJECT_NAME in $PWD"
}

# scaffold_use tool@version...: add tools to mise.toml, pinned to the exact resolved version.
scaffold_use() { mise use --quiet --pin --path mise.toml "$@"; }

# scaffold_task name [mise tasks add flags] -- command words...
# Adds a standard task with its shared alias and description, unless mise.toml already has it.
scaffold_task() {
  local name=$1
  shift
  if grep -q "^\[tasks\.${name}\]" mise.toml; then
    echo "scaffold: task $name already exists, kept"
    return 0
  fi
  mise tasks add --path mise.toml "$name" --alias "${SCAFFOLD_ALIAS[$name]}" \
    --description "${SCAFFOLD_DESC[$name]}" "$@"
}

# scaffold_ignore pattern...: add lines to .gitignore that are not there yet.
scaffold_ignore() {
  touch .gitignore
  local line
  for line in "$@" mise.local.toml; do
    grep -qxF "$line" .gitignore || echo "$line" >>.gitignore
  done
}

# scaffold_file path: write stdin to path, unless it exists.
scaffold_file() {
  if [[ -e $1 ]]; then
    cat >/dev/null
    return 0
  fi
  mkdir -p "$(dirname "$1")"
  cat >"$1"
}

# scaffold_done: add the check task, then show what was set up.
scaffold_done() {
  scaffold_task check --depends lint --depends test
  echo
  mise tasks ls
  echo
  echo "scaffold: done. Try: mise run dev | mise run check"
}

# scaffold_js_common: files shared by the node and bun scaffolds (Biome config, entry point).
scaffold_js_common() {
  scaffold_file biome.json <<'JSON'
{
  "vcs": { "enabled": true, "clientKind": "git", "useIgnoreFile": true },
  "formatter": { "indentStyle": "space" },
  "files": { "includes": ["**", "!dist", "!node_modules"] }
}
JSON
  scaffold_file src/index.ts <<'TS'
export function greet(name: string): string {
  return `Hello, ${name}!`;
}

if (import.meta.main) {
  console.log(greet("world"));
}
TS
}
