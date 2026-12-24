---
name: add-package
description: Add (or remove) a CLI, GUI app, font, or dev toolchain to the Mac setup (config.macos.toml) or the cloud one (config.linux.toml), choosing brew:/brew-cask:, apt: or mise [tools] by the repo rule. Use when asked to install, add, or drop a tool or app.
---

# Add a package or tool

## 1. Decide where it goes

Mac entries go in `config.macos.toml`, cloud ones in `config.linux.toml`. Cloud gets CLI tools only.

| It is... | Goes in | Key format |
| --- | --- | --- |
| A GUI app or font | `[bootstrap.packages]`, apps block | `"brew-cask:<cask>" = "latest"` |
| A general CLI (bat, gh, jq, ...) | `[bootstrap.packages]`, matching comment group | `"brew:<formula>" = "latest"` |
| A dev toolchain used in most projects (Go, Python, uv, Bun, Rust, Node, Flutter) | `[tools]` | `<tool> = "<version or latest>"` |
| A CLI Claude needs in cloud sessions | `config.linux.toml`, `[bootstrap.packages]` | `"apt:<package>" = "latest"` |
| A tool only some projects use (terraform, sqlc, goreleaser, cloud CLIs) | **That project's `mise.toml`**, not here. Say so and stop. | |

If unsure between brew and `[tools]`: does a project ever need to pin its version? Yes means `[tools]`
(or the project), no means brew. Never suggest running the `brew` CLI: mise installs brew packages.

## 2. Find the exact name

- Formula vs cask matters (`docker-desktop` is a cask, `docker` is a formula). Third-party taps use
  `"brew:owner/tap/name"`.
- Check the name exists. In the container, `formulae.brew.sh` is usually blocked by the network, so
  if you cannot confirm it, say so and let `mbd` on the Mac confirm it.
- For `[tools]`, the mise registry name (e.g. `uv`, `bun`). Check https://mise.jdx.dev/registry.html
  when unsure.

## 3. Edit the platform file

- Insert in the right comment group, keep alphabetical order inside the group where it already is.
- Add a short trailing comment only when the reason is not obvious (e.g. keg-only, replaces X).
- Keg-only formulae (like `libpq`) need their `bin` on PATH in `~/.config/zsh/.zshenv`, which is a
  tracked dotfile, not in this repo. Point that out.
- Alternative on the Mac: `mise bootstrap packages use -g brew-cask:<name>` writes the entry to
  `config.toml` and installs it. Move the line into its group in `config.macos.toml` afterwards.

## 4. Validate and preview

```sh
python3 -c 'import tomllib; tomllib.load(open("config.macos.toml","rb")); print("ok")'
```

On the Mac: `mise bootstrap --only packages --dry-run` (or `--only tools`), then `/bootstrap-apply`.

## 5. Ship

Commit on a branch and open a PR on this repo. The other Mac picks it up on its next `mb`.

## Removing a package

Deleting the line does **not** uninstall it, and brew entries do not support `state = "absent"`.
For formulae, the explicit cleanup is (preview first, it also removes undeclared formulae that the
old Homebrew installed):

```sh
mise bootstrap packages prune --manager brew --dry-run
mise bootstrap packages prune --manager brew
```

For casks, check the current brew-cask docs for prune support before suggesting it; otherwise give
Erryk the manual uninstall step for each Mac.
