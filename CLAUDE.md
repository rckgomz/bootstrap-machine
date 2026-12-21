# CLAUDE.md

Guidance for Claude Code in this repository.

## What this repo is

Erryk's **global mise config**. It is cloned as a plain git checkout into `~/.config/mise`
on every Mac (`mise bootstrap --adopt https://github.com/rckgomz/bootstrap-machine.git`) and
`mise bootstrap` turns a fresh Mac into the full setup. There is no build, no tests, no app:
the product is `config.toml` plus two shell scripts.

| Repo | Role |
| --- | --- |
| `rckgomz/bootstrap-machine` (this one) | mise global config: tools, brew packages, apps, SSH, shell, dotfile declarations. **No secrets, ever.** |
| `rckgomz/dotfiles` (private) | `mise dot` origin. mise writes it (history of tracked files under `home/`, plus `.mise-history/`). Never edit it by hand and never track `~/.config/mise` there. |

Rule: mise config lives here, dotfile *contents* live in the dotfiles origin.

## Layout

- `config.toml`: the whole Mac setup, in this order: `[tools]`, `[bootstrap.macos]`,
  `[bootstrap.brew]`, `[bootstrap.packages]` (grouped by comment headers: general CLIs,
  cloud/deploy, build/CI, libraries, apps), `[bootstrap.settings.macos]` (login items, defaults,
  host checks; power is per Mac in `config.local.toml`), `[bootstrap.ssh]`, `[bootstrap.settings.git]`, shell activation and the
  `~/.zshenv` block, `[env]`, `[shell_alias]`, `[dotfiles]` (track entries), history watcher.
- `tasks/scaffold/`: global file tasks `scaffold:<go|python|bun|node|rust|flutter>` that start a
  project with one shared layout (pinned tools, standard tasks install/dev/test/lint/fmt/build/check).
  Helpers in `_lib.sh` (keep it non-executable). New languages follow the same task names.
- `scripts/brew-handover.sh`: one-time, dry-run-by-default handover of Homebrew-installed
  packages to mise. Writes a marker so it never runs twice without `--force`.
- `scripts/dotfiles-pull.sh` (`pre-dotfiles` hook: `mise dot sync` + `pull`) and `scripts/rex-themes.sh`
  (`final` hook: imports the `rex/themes/` files Rex lacks). Both run on every `mb`, so they must stay
  safe to repeat and always exit 0.
- `scripts/wallpaper.sh` (`final` hook): downloads the Rosé Pine wallpaper once (pinned, sha256) and sets it
  only on that first download.
- `cloud/setup.sh`: setup script for Claude Cloud envs (Linux). Cloud does **not** adopt this
  config; it installs mise and runs `mise install` per project `mise.toml`.
- `git/allowed_signers`: public signing key(s) for local signature checks (linked to `~/.config/git/allowed_signers`).
- `claude/settings.json`: keys merged into `~/.claude/settings.json` (mise `hook-env` SessionStart
  hook for Claude Code). Merge entry, so Claude Code keeps the rest of that file.
- `claude/mods/rose-pine`, `claude/themes/`: Rosé Pine for the Claude apps (a mod; don't edit the generated
  `make-colors.js`) and for the Claude Code terminal UI.
- `ripgrep/config`: rg defaults and colors (via `RIPGREP_CONFIG_PATH`). `delta/`: official Rosé Pine port for delta,
  included from `~/.gitconfig` (`include.path`).
- `bat/themes/`, `lsd/`, `rex/themes/`: Rosé Pine files. Theme choice for every tool: **Rosé Pine (main) in
  dark mode, Dawn in light**. Terminal tools use ANSI color numbers where they can, so they follow Rex.
- `.gitignore`: `*.local.toml` (machine-only overrides), never committed.

## Targets

- Mac Studio (primary) and MacBook Air: identical, both use `config.toml` as is.
- Claude Cloud envs: ephemeral Linux, toolchains only, no brew, no GUI, no SSH agent, HTTPS only.
  If a platform split is ever needed, use `config.macos.toml` / `config.linux.toml`, not
  conditionals in `config.toml`.

## Rules for changes

- **brew vs mise.** `[bootstrap.packages]` `brew:` / `brew-cask:` = GUI apps and general CLIs.
  `[tools]` = dev toolchains (Go, Python/uv, Bun, Rust, Node, Flutter). Project-only tools
  (terraform, sqlc, goreleaser, aws/gcloud CLIs, ...) go in that project's `mise.toml`, not here.
  The `brew` CLI is not used: mise installs brew packages itself.
- **Secrets** come from 1Password only. Never commit tokens, `hosts.yml`, keys, or `.env`.
  SSH goes through the 1Password agent (`[bootstrap.ssh.config."*"]`).
- **Preview before apply.** Every change is checked with `mise bootstrap --dry-run` (alias `mbd`)
  before `mise bootstrap --yes` (`mb`). Never set the global `yes = true` setting: it would also
  auto-trust any project's `mise.toml`.
- **Idempotent.** Declarative sections are naturally idempotent; hooks and `[tasks.bootstrap]`
  run every time, so keep them safe to repeat.
- **Shell.** zsh with `ZDOTDIR=~/.config/zsh`, no Oh My Zsh. `[bootstrap.mise_shell_activate]
  zsh = false` on purpose: `~/.config/zsh/.zshrc` (a tracked dotfile) activates mise itself.
  Do not let bootstrap write `~/.zshrc` or `~/.zprofile`. Aliases go in `[shell_alias]`.
- **Removing a package**: deleting a `brew:`/`brew-cask:` line does not uninstall it, and
  brew does not support `state = "absent"`. Formulae are cleaned up with
  `mise bootstrap packages prune --manager brew` (dry-run first: it removes every undeclared formula).
- **mise moves fast.** Check https://mise.jdx.dev/bootstrap.html and its subpages (source:
  `jdx/mise` `docs/` on GitHub) before using a key or flag from memory.
- **Scope.** MVP first: Studio, then Air, then cloud. Flag over-scoping.
- Changes go through PRs on this repo. Keep `README.md` in step with `config.toml` when a
  workflow changes.

## Validating without a Mac

`mise bootstrap` only really runs on the Macs. In a cloud container, at least check the TOML:

```sh
python3 -c 'import tomllib,sys; tomllib.load(open("config.toml","rb")); print("ok")'
for f in scripts/*.sh cloud/setup.sh; do bash -n "$f"; done
```

Then ask Erryk to run `mbd` on the Studio and share the output before merging anything that
changes packages, dotfiles, or shell setup.

## Commands (on a Mac)

```sh
mbd                                  # mise bootstrap --update --dry-run
mb                                   # mise bootstrap --update --yes
mbup                                 # ... --upgrade --yes (also upgrade packages/tools)
mise bootstrap --only packages --dry-run   # preview one part (see run order in the docs)
mise bootstrap status --missing      # drift check, exit 1 if anything differs
mise bootstrap plan                  # declarative diff (packages, files, services, repos)
mise dot status                      # tracked dotfiles and their history
```

## Skills in this repo

- `/add-package`: add a brew package, app, or mise tool, in the right section.
- `/bootstrap-apply`: the dry-run, review, apply, verify loop.
- `/track-dotfile`: start tracking a new dotfile through the dotfiles origin.
