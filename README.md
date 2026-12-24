# bootstrap-machine

My global [mise](https://mise.jdx.dev/) config. It lives at `~/.config/mise` on every Mac
and in Claude Cloud, and sets the machine up with [`mise bootstrap`](https://mise.jdx.dev/bootstrap.html).

| Repo | Role |
| --- | --- |
| `rckgomz/bootstrap-machine` (this one) | Global mise config: tools, brew packages, apps, SSH, shell. A plain git checkout at `~/.config/mise`. **No secrets, ever.** |
| `rckgomz/dotfiles` (private) | `mise dot` origin: mise-owned history of tracked files (`~/.config/zsh/`, `~/.gitconfig`, ...). |

**brew** (`[bootstrap.packages]`) for apps and general CLIs, **mise** (`[tools]`) for dev
toolchains (Go, Python/uv, Bun, Rust, Node, Flutter). Projects pin their own versions in `mise.toml`.
The config comments explain each setting; this file covers the workflows.

| File | Loads on |
| --- | --- |
| `config.toml` | Every machine (Claude's global instructions) |
| `config.macos.toml` | The Macs: toolchains, brew packages, apps, macOS settings, shell, themes, dotfiles |
| `config.linux.toml` | Claude Cloud (Ubuntu): CLI tools with apt, nothing else |

`auto_env` in `miserc.toml` picks the platform file.

## New Mac (Studio or Air, same setup)

```sh
# 1. Install mise (no Homebrew needed: mise installs the brew:/brew-cask: packages itself)
curl -fsSL https://mise.run | sh && export PATH="$HOME/.local/bin:$PATH"

# 2. Adopt this repo as the global config (HTTPS: no SSH key yet) and preview.
#    ~/.config/mise must be missing or empty: move an existing one aside first.
mise bootstrap --adopt https://github.com/rckgomz/bootstrap-machine.git --dry-run
mise bootstrap --adopt https://github.com/rckgomz/bootstrap-machine.git --yes

# 3. Open 1Password, sign in, Settings > Developer > "Use the SSH agent". Check:
ssh -T git@github.com

# 4. Switch this checkout to SSH so you can push config changes
git -C ~/.config/mise remote set-url origin git@github.com:rckgomz/bootstrap-machine.git

# 5. Restore tracked dotfiles from the dotfiles origin (.git moves aside: see below)
mv ~/.config/mise/.git ~/.config/mise-git.aside
mise bootstrap --adopt git@github.com:rckgomz/dotfiles.git --replace-history --take-remote-all --dry-run
mise bootstrap --adopt git@github.com:rckgomz/dotfiles.git --replace-history --take-remote-all --yes
mv ~/.config/mise-git.aside ~/.config/mise/.git
git -C ~/.config/mise status   # only config.local.toml (gitignored) should be new
mise dot status                # origin connected, no conflicts
exec zsh -l                    # picks up ZDOTDIR, mise activate and the mb/mbd aliases
```

Then name the Mac and set its power settings in `~/.config/mise/config.local.toml` (not committed):

```toml
[history]
machine = "studio" # "air" on the MacBook Air: keeps Spaceman's config per Mac

[bootstrap.settings.macos.power]
autorestart = true # Studio only: come back after a power cut
```

> **Why step 5 hides `.git`.** `--adopt` refuses when `~/.config/mise` is a checkout of another
> repo ([docs](https://mise.jdx.dev/bootstrap/from-repository.html#shared-dotfile-history)), and
> `mise dot origin set` fails on a second Mac with "histories are unrelated"
> ([docs](https://mise.jdx.dev/dotfiles/sync.html#resolve-unrelated-histories)). The dotfiles
> origin only holds `home/` paths, so the checkout is never written. `--replace-history` drops
> this Mac's local checkpoints (`mise dot undo` restores them), `--take-remote-all` takes the shared
> version of every file; add `--keep-local <path>` to keep one. Put `.git` back right after.

## Day to day

```sh
mbd    # mise bootstrap --update --dry-run          (pull this repo, preview)
mb     # mise bootstrap --update --yes              (apply, no prompts)
mbup   # mise bootstrap --update --upgrade --yes    (also upgrade packages and tools)
mise bootstrap status --missing                     # anything drifted?
```

`--yes` is per command on purpose: the global `yes = true` setting would also auto-trust any
cloned project's `mise.toml`, which can run code from it.

### Changing the config

1. Branch, edit `config.macos.toml` or `config.linux.toml` (the `/add-package` and `/track-dotfile` skills know where things go).
2. On the Studio, with the branch checked out in `~/.config/mise`: `mbd`, check the preview, then `mb`.
3. Open a PR and **squash-merge** it. The other Mac picks it up on its next `mb`.

A cloud session can only run the Linux part. For a Mac change, check the TOML there
(`python3 -c 'import tomllib; tomllib.load(open("config.macos.toml","rb"))'`) and run `mbd` on the
Studio before merging.

- **Dotfiles**: declared as `[dotfiles]` entries with `mode = "track"`; `mise dot status` lists them.
  To track another file, add an entry (no `mise dot track`). Never track `~/.config/mise`.
  `mb` runs `mise dot sync` + `pull` first ([`scripts/dotfiles-pull.sh`](scripts/dotfiles-pull.sh)),
  so edits from the other Mac arrive too; it never overwrites a conflict and prints what to run.
- **Removing a package**: deleting the line doesn't uninstall it. Formulae:
  `mise bootstrap packages prune --manager brew --dry-run` (it removes every undeclared formula).
- **Homebrew handover** (once, on a Mac that had Homebrew):
  [`scripts/brew-handover.sh`](scripts/brew-handover.sh) (dry run), `--apply`, then `mb`.

## Shell and CLI tools

zsh with `ZDOTDIR=~/.config/zsh`, no Oh My Zsh. `~/.zshenv` gets one managed block that sets
`ZDOTDIR`; everything else (`.zshenv`, `.zprofile`, `.zshrc`, `plugins/`, Starship) is a tracked
dotfile. Aliases live in `[shell_alias]`; machine-only tweaks in `~/.config/zsh/local.zsh`.
launchd scripts don't read zsh files: use `#!/usr/bin/env zsh` or `mise x -- cmd`.

`ls` is `lsd`, `cat` is `bat` (`rcat` is the real one, piped output stays plain), `man` is `batman`,
git diffs go through `delta`, `less` opens archives and PDFs through `batpipe`, and fzf uses `fd`
with bat/lsd previews.

**Theme: Rosé Pine (main) in dark mode, Dawn in light**, everywhere, or **macOS**: Apple's system
colors from the [Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/color)
(default dark set, increased-contrast light set, every text color at least 4.5:1), applied the same way. Picked per Mac:

```sh
mise run theme            # which one this Mac uses
mise run theme macos      # preview, confirm, apply (-y skips the question)
mise run theme rose-pine
```

The macOS theme is the config environment `theme-macos` (`config.theme-macos.toml`, loaded on top of
`config.macos.toml`); the task selects it in `~/.config/mise/miserc.local.toml`, so `mb` keeps each Mac's
choice. Rex holds each palette (Rosé Pine / Dawn, or macOS System Dark / Light), and fzf, lsd, Starship,
zsh highlighting, rg and jq pick colors by ANSI number with each theme's roles, so they follow it
in dark and light mode. bat uses the Rosé Pine files or its `ansi` theme, delta, Claude Code and
macOS (accent, wallpaper) get each theme's colors, the Claude apps get the Rosé Pine or macOS mod, and Zed uses Rosé Pine or macOS Classic (no Zed theme uses the system colors). The macOS palette and roles are listed at
the top of `config.theme-macos.toml`. Rex themes are imported by a `final` hook, which retries on
the next `mb` if Rex isn't open. Zed, Starship, lsd and `.zshrc` sync between Macs, so give both
Macs the same theme. **By hand** after switching: the wallpaper (Golden Gate) and Chrome once per profile: [rose-pine/google-chrome](https://github.com/rose-pine/google-chrome),
or Settings > Appearance > Reset to default for macOS (Chrome then follows the system).

**Fonts**: FiraCode Nerd Font (Mono for code) at 13 in Rex, Zed and Terminal. Terminal's is set by a
`final` hook (`scripts/terminal-font.sh`); quit Terminal before `mb`, or the hook skips it.
TextEdit's fonts are macOS defaults in `config.macos.toml`, but TextEdit keeps them in a protected
container, so **give Rex Full Disk Access once per Mac** (System Settings > Privacy & Security >
Full Disk Access, add Rex, restart it). Without it, `mb` sets everything else and ends with an
error naming the TextEdit keys.

## Mac to Mac

`ssh studio` / `ssh air` go over Tailscale with the 1Password "SSH: Mac to Mac" key.
Turn on Remote Login on each Mac. `authorized_keys` is in exact mode (only that key logs in):
apply it at the Mac, not over SSH.

## Commit signing and a stolen Mac

Every commit and tag on both Macs is signed with one SSH key in 1Password ("Git signing"), through
`op-ssh-sign` (Touch ID). One key, not one per Mac: 1Password syncs every key to every device, so
the real boundary is the 1Password account. Claude Code commits on a Mac wait for the same Touch ID
prompt (unattended runs time out). Cloud commits are unsigned: **squash-merge** their PRs so `main`
only gets Verified commits.

If a Mac is stolen or compromised, from another device:

1. **1Password**: deauthorize the Mac on 1Password.com, change the account password (and Secret
   Key if exposed). The Mac can no longer sign, SSH or read secrets.
2. **GitHub**: Settings > Sessions, sign it out. Delete the signing and SSH auth keys. Revoke the
   `GH_TOKEN` in the 1Password Dev vault and make a new one.
3. **Rotate keys**: new signing key in 1Password, public half into `user.signingkey` in
   `config.macos.toml` and `git/allowed_signers`, add it on GitHub as a Signing Key, commit, `mb` on the
   other Mac. Same for the SSH auth key (Authentication Key).
4. Lock or erase the Mac from Find My.

## New project (scaffold tasks)

```sh
mise run scaffold:go my-api            # also: --module github.com/me/my-api
mise run scaffold:python my-tool       # --version 3.14
mise run scaffold:bun my-app
mise run scaffold:node my-app
mise run scaffold:rust my-cli
mise run scaffold:flutter my_app       # --org com.mycompany --platforms ios,android
```

Each gets a `mise.toml` with pinned tools, a `.gitignore`, a git repo on `main`, a hello-world with
one test, and the same tasks: `install` (i), `dev` (d), `test` (t), `lint` (l), `fmt` (f),
`build` (b), `check` (c). Re-running is safe: it keeps existing files and tasks.

## Claude Code

Following [mise's agent docs](https://mise.jdx.dev/agents.html):

- A `SessionStart` hook (merged into `~/.claude/settings.json` from
  [`claude/settings.json`](claude/settings.json)) runs `mise hook-env` before each command, so the
  agent gets the project's tools and `[env]`. Restart sessions after the first `mb`.
- Merge entries also share settings across both Macs: [`claude/settings.json`](claude/settings.json),
  [`claude/claude.json`](claude/claude.json) (`~/.claude.json` prefs and user MCP servers) and
  [`claude/desktop.json`](claude/desktop.json) (desktop app). Merge owns only those keys. Quit the
  desktop app before the first `mb` on a new Mac. Only plugins wanted in every project go here.
- `~/.claude/CLAUDE.md`, the instructions Claude loads in every project, links to
  [`claude/global.md`](claude/global.md). Change it with a PR. It's public: the git email stays in
  `~/.gitconfig` (a tracked dotfile).
  Credentials, history and sessions are never synced.
- Secrets: fnox maps names to 1Password **Dev** vault items (`~/.config/fnox/config.toml`, a
  tracked dotfile, references only). CLIs get tokens per command through wrappers in
  `~/.config/zsh/cli-wrappers.zsh`. To add one: item in Dev, line in fnox config, one wrapper.
- A `post-tools` hook links mise's own skill into `~/.claude/skills/mise`.

## Claude Cloud environments

Cloud sessions run the same `mise bootstrap`, which on Linux installs only the CLI tools in
[`config.linux.toml`](config.linux.toml) (`rg`, `fd`, `fzf`, `jq`, `yq`, `shellcheck`, `shfmt`) and links
Claude's global instructions. Put this one line in the environment's setup script:

```sh
bash -c "$(curl -fsSL https://raw.githubusercontent.com/rckgomz/bootstrap-machine/main/cloud/setup.sh)"
```

[`cloud/setup.sh`](cloud/setup.sh) installs mise (from `mise.run`, or npm when that is blocked), adopts
this repo and bootstraps, then runs `mise install` per project. The environment is cached, so changes here
arrive when its cache is rebuilt. Project tools download from their own hosts, so the network policy must
allow them. Secrets, only when a project needs them: fnox with a Dev-only `OP_SERVICE_ACCOUNT_TOKEN`.
