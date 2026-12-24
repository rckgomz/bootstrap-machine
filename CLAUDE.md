# CLAUDE.md

Erryk's **global mise config**, cloned into `~/.config/mise` on every Mac and in Claude Cloud
(`mise bootstrap --adopt`). No build, no app: the product is the `config*.toml` files plus a few scripts.
`README.md` has the workflows; the config comments explain each setting.

| Repo | Role |
| --- | --- |
| `rckgomz/bootstrap-machine` (this one) | mise config: tools, packages, apps, SSH, shell, dotfile declarations. **No secrets, ever.** |
| `rckgomz/dotfiles` (private) | `mise dot` origin, written by mise. Never edit it by hand; never track `~/.config/mise` there. |

Rule: mise config lives here, dotfile *contents* live in the dotfiles origin.

## Key files

- `config.toml`: shared by every machine. `config.macos.toml`: the Macs, nearly everything, in run order.
  `config.linux.toml`: Claude Cloud, CLI tools only. `miserc.toml` (`auto_env`) picks the platform file.
- `config.local.toml`: per Mac, gitignored.
  `config.theme-macos.toml`: the macOS theme module (selected in `miserc.local.toml`).
- `scripts/`: bootstrap hooks (`dotfiles-pull`, `rex-themes`, `wallpaper`, `terminal-font`, with `_theme.sh`) and one-time `brew-handover`.
- `claude/`: sources for the merge entries (`settings.json`, `claude.json`, `desktop.json`), the mod, themes and
  `global.md` (Claude's instructions for every project, Macs and cloud: public, under 60 lines).
- `tasks/scaffold/`: `scaffold:<lang>` tasks, helpers in `_lib.sh`. `tasks/theme`: the theme switch.
- `bat/`, `delta/`, `rex/`, `zed/`, `starship/`, `lsd/`, `ripgrep/`, `zsh/`, `git/`: theme and signer files linked or imported by `config.macos.toml`.

## Targets

- Mac Studio (primary) and MacBook Air: identical, both use `config.macos.toml`. Per-Mac values
  (power, `[history] machine`) go in the uncommitted `config.local.toml`.
- Claude Cloud envs (Ubuntu): `cloud/setup.sh` adopts this config and runs `mise bootstrap`, then
  `mise install` per project. CLI tools (`apt:`) and Claude's instructions only: no apps, themes, shell
  setup, tracked dotfiles or secrets. Split by platform file, not with conditionals.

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
  every entry in `config.theme-macos.toml` an override of a `config.macos.toml` key or dotfile id. Don't edit the generated
  `claude/mods/rose-pine/hooks/make-colors.js`. Keep `tasks/scaffold/_lib.sh` non-executable.
- **mise moves fast.** Check https://mise.jdx.dev/bootstrap.html and its subpages (source:
  `jdx/mise` `docs/`) before using a key or flag from memory.
- **Scope.** MVP first: Studio, then Air, then cloud. Flag over-scoping.
- Changes go through PRs. Keep `README.md` in step when a workflow changes.

## Validating without a Mac

The Mac part of `mise bootstrap` only runs on the Macs; the Linux part runs in a cloud container
(try it with a throwaway `HOME`). There, at least check:

```sh
python3 -c 'import tomllib,glob; [tomllib.load(open(f,"rb")) for f in glob.glob("*.toml")]; print("ok")'
for f in scripts/*.sh cloud/setup.sh; do bash -n "$f"; done
```

Then ask Erryk to run `mbd` on the Studio and share the output before merging anything that
changes packages, dotfiles, or shell setup. The `/bootstrap-apply` skill has the full Mac loop.
