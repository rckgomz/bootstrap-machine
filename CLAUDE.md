# CLAUDE.md

Erryk's **global mise config**, cloned into `~/.config/mise` on every Mac
(`mise bootstrap --adopt`). No build, no app: the product is `config.toml` plus a few scripts.
`README.md` has the workflows; `config.toml` comments explain each setting.

| Repo | Role |
| --- | --- |
| `rckgomz/bootstrap-machine` (this one) | mise config: tools, packages, apps, SSH, shell, dotfile declarations. **No secrets, ever.** |
| `rckgomz/dotfiles` (private) | `mise dot` origin, written by mise. Never edit it by hand; never track `~/.config/mise` there. |

Rule: mise config lives here, dotfile *contents* live in the dotfiles origin.

## Key files

- `config.toml`: everything, in run order. `config.local.toml`: per Mac, gitignored.
  `config.theme-macos.toml`: the macOS theme module (selected in `miserc.local.toml`).
- `scripts/`: bootstrap hooks (`dotfiles-pull`, `rex-themes`, `wallpaper`, `terminal-font`, with `_theme.sh`) and one-time `brew-handover`.
- `claude/`: sources for the merge entries (`settings.json`, `claude.json`, `desktop.json`), the mod, themes and
  `rules/global.md` (Claude's instructions for every project, Macs and cloud: public, under 60 lines).
- `tasks/scaffold/`: `scaffold:<lang>` tasks, helpers in `_lib.sh`. `tasks/theme`: the theme switch.
- `bat/`, `delta/`, `rex/`, `zed/`, `starship/`, `lsd/`, `ripgrep/`, `zsh/`, `git/`: theme and signer files linked or imported by `config.toml`.

## Targets

- Mac Studio (primary) and MacBook Air: identical, both use `config.toml`. Per-Mac values
  (power, `[history] machine`) go in the uncommitted `config.local.toml`.
- Claude Cloud envs: don't adopt this config; `cloud/setup.sh` runs `mise install` per project.
  If a platform split is ever needed, use `config.macos.toml` / `config.linux.toml`, not conditionals.

## Rules for changes

- **brew vs mise.** `brew:` / `brew-cask:` in `[bootstrap.packages]` = GUI apps and general CLIs.
  `[tools]` = dev toolchains. Project-only tools go in that project's `mise.toml`.
  Never use the `brew` CLI: mise installs brew packages itself.
- **Secrets** come from 1Password (fnox, Dev vault). Never commit tokens, `hosts.yml`, keys, `.env`.
- **Preview before apply**: `mbd`, then `mb`. Never set the global `yes = true`.
- **Idempotent.** Hooks run on every `mb`: keep them safe to repeat, and the hook scripts in
  `scripts/` must always exit 0.
- **Shell.** `[bootstrap.mise_shell_activate] zsh = false` on purpose: the tracked
  `~/.config/zsh/.zshrc` activates mise. Never let bootstrap write `~/.zshrc` or `~/.zprofile`.
- **Merge entries replace arrays.** `merge = true` owns only its keys, but a list such as
  `hooks.SessionStart` is replaced whole: keep every hook in `claude/settings.json`, or the next `mb` drops it.
- **Theme**: Rosé Pine (main) in dark mode, Dawn in light, for every tool; or the macOS theme
  (`config.theme-macos.toml`, switched by `mise run theme`). Theme a new tool in both, and keep
  every entry in `config.theme-macos.toml` an override of a `config.toml` key or dotfile id. Don't edit the generated
  `claude/mods/rose-pine/hooks/make-colors.js`. Keep `tasks/scaffold/_lib.sh` non-executable.
- **mise moves fast.** Check https://mise.jdx.dev/bootstrap.html and its subpages (source:
  `jdx/mise` `docs/`) before using a key or flag from memory.
- **Scope.** MVP first: Studio, then Air, then cloud. Flag over-scoping.
- Changes go through PRs. Keep `README.md` in step when a workflow changes.

## Validating without a Mac

`mise bootstrap` only really runs on the Macs. In a cloud container, at least check:

```sh
python3 -c 'import tomllib; tomllib.load(open("config.toml","rb")); print("ok")'
for f in scripts/*.sh cloud/setup.sh; do bash -n "$f"; done
```

Then ask Erryk to run `mbd` on the Studio and share the output before merging anything that
changes packages, dotfiles, or shell setup. The `/bootstrap-apply` skill has the full Mac loop.
