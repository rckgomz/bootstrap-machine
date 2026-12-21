# bootstrap-machine

My global [mise](https://mise.jdx.dev/) config. It lives at `~/.config/mise` on every Mac
and sets the machine up with [`mise bootstrap`](https://mise.jdx.dev/bootstrap.html).

| Repo | Role |
| --- | --- |
| `rckgomz/bootstrap-machine` (this one) | Global mise config: tools, brew packages, apps, SSH, shell. A plain git checkout at `~/.config/mise`. **No secrets, ever.** |
| `rckgomz/dotfiles` (private) | `mise dot` origin: mise-owned history of tracked files (`~/.config/zsh/`, `~/.gitconfig`, ...). |

Split of duties: **brew** (`[bootstrap.packages]`) for apps and general CLIs,
**mise** (`[tools]`) for dev toolchains (Go, Python/uv, Bun, Rust, Node, Flutter).
Projects pin their own versions in `mise.toml`.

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

# 5. Restore tracked dotfiles from the dotfiles origin (see the note below for why .git moves aside)
mv ~/.config/mise/.git ~/.config/mise-git.aside
mise bootstrap --adopt git@github.com:rckgomz/dotfiles.git --replace-history --take-remote-all --dry-run
mise bootstrap --adopt git@github.com:rckgomz/dotfiles.git --replace-history --take-remote-all --yes
mv ~/.config/mise-git.aside ~/.config/mise/.git
git -C ~/.config/mise status   # only config.local.toml (gitignored) should be new
mise dot status                # origin connected, no conflicts
exec zsh -l                    # new shell: picks up ZDOTDIR, mise activate and the mb/mbd aliases
```

> **Why step 5 hides `.git`.** `mise bootstrap --adopt <setup repo>` refuses when `~/.config/mise`
> is a git checkout whose `origin` is a different repository
> ([docs](https://mise.jdx.dev/bootstrap/from-repository.html#shared-dotfile-history)), and
> `mise dot origin set` on a machine that already saved checkpoints of its own files fails with
> "local and origin histories are unrelated"
> ([docs](https://mise.jdx.dev/dotfiles/sync.html#resolve-unrelated-histories)). The guard only
> checks that `~/.config/mise/.git` exists, and the dotfiles origin holds only `home/` paths, so
> the checkout itself is never written. `--replace-history` drops this Mac's own local checkpoints
> (the replaced file versions are saved first, so `mise dot undo` restores them) and
> `--take-remote-all` takes the shared version of every file that differs. Add
> `--keep-local <path>` for any file to keep as it is on this Mac. Put `.git` back right after.

## Dotfiles

Tracked dotfiles are declared in `config.toml` (`[dotfiles]` entries with `mode = "track"`):
`~/.config/zsh`, `~/.config/starship/starship.toml`, `~/.gitconfig`, `~/.config/git/ignore`,
`~/.config/gh/config.yml`, `~/.config/zed/settings.json`, `~/.config/1Password/ssh/agent.toml`,
`~/.config/ripgrep/config`, `~/.config/lsd`, `~/.config/fnox/config.toml`. To track another file, add an entry there
and push (no `mise dot track`). The history watcher saves edits and syncs them to the private
`rckgomz/dotfiles` origin. `mise dot status` shows what is tracked.

Spaceman's `~/Library/Application Support/Spaceman/config.toml` is tracked with a
[machine variant](https://mise.jdx.dev/dotfiles/history.html#machine-variants): each Mac keeps
its own version (Studio multi-monitor, Air single screen) and sync never copies one onto the
other. Name each Mac's stream once in its `~/.config/mise/config.local.toml` (not committed):

```toml
[history]
machine = "studio" # "air" on the MacBook Air
```

`mise dot history --path "~/Library/Application Support/Spaceman/config.toml"` shows that Mac's versions.

Do **not** track `~/.config/mise`: this repo syncs it through git.

## macOS settings

`config.toml` declares the parts of the Mac that both Macs share, taken from the Studio:

- **Login items** (`[bootstrap.settings.macos.login_items]`): 1Password, Spaceman, Rex, Tailscale,
  Claude, Notion, Notion Calendar. Additive, so apps that register themselves stay. GUI apps go
  here, not in launchd agents.
- **Defaults**: Finder path bar, status bar and list view; dark mode; full keyboard navigation;
  macOS edge-drag tiling off (Spaceman tiles); Rex's SSH agent (1Password) and Remote Control on (so the `rex` CLI and agents can drive it). Rex keeps
  its settings in the `com.superlogical.rex` prefs domain, so there is no Rex dotfile to track.
- **Rex theme (Rosé Pine)**: [`rex/themes/`](rex/themes) holds Ghostty-format files for Rosé Pine
  (dark) and Rosé Pine Dawn (light). mise can't write them to Rex's preferences (binary data, random id
  per Mac), so `mb` ends with [`scripts/rex-themes.sh`](scripts/rex-themes.sh), which imports
  the ones Rex doesn't have; an import also selects the theme. Rex must be open with Remote Control on
  (this config turns it on). If not, `mb` says so and the next run tries again.
- **Dotfiles from the other Mac**: before the dotfiles step, [`scripts/dotfiles-pull.sh`](scripts/dotfiles-pull.sh) runs `mise dot sync` and `mise dot pull`, so one `mb`
  brings everything. It needs 1Password unlocked, waits up to a minute, and never overwrites a
  conflict: it prints what to run instead.
- **macOS (Rosé Pine)**: purple accent, iris text selection, and the dynamic "leafy" wallpaper from
  [rose-pine/wallpapers](https://github.com/rose-pine/wallpapers) (CC0), which follows light and dark.
  [`scripts/wallpaper.sh`](scripts/wallpaper.sh) downloads it once to `~/Pictures/Wallpapers` (pinned commit,
  sha256 checked) and sets it only that first time, so a wallpaper you pick later stays.
- **Rosé Pine everywhere else**: Rosé Pine in dark mode, Dawn in light. Starship, zsh highlighting,
  fzf, lsd, ripgrep and jq use ANSI color numbers, so they follow whatever theme the terminal has. bat has both
  official themes ([`bat/themes/`](bat/themes)) and picks by the terminal background; a `post-dotfiles`
  hook rebuilds its cache. Zed installs its extensions itself (`auto_install_extensions`: Rosé Pine,
  icons, TOML/Tombi, Dart, Docker, git files). The mise extension
  ([hverlin/mise-zed](https://github.com/hverlin/mise-zed)) isn't in Zed's registry yet: `mb` clones it
  to `~/.local/share/zed-dev-extensions/mise-zed`, then once per Mac run `zed: install dev extension` and pick that folder. Starship, zsh, lsd, ripgrep and Zed live in tracked dotfiles, not here. **Chrome is manual**, once per Chrome profile: install Rosé Pine
  from the Chrome Web Store (links in [rose-pine/google-chrome](https://github.com/rose-pine/google-chrome)).
- **Host checks** (`[bootstrap.settings.macos.expect]`): FileVault on, no automatic login, password
  after sleep. mise can't set these; `mise bootstrap` fails and prints the fix if one drifts.

**SSH between the Macs**: `ssh studio` / `ssh air` go over Tailscale, and both Macs trust the
1Password "SSH: Mac to Mac" key in `authorized_keys` (`[bootstrap.ssh]`). Turn on Remote Login on each Mac.
`authorized_keys` is in exact mode: only that key may log in. Apply it at the Mac, not over SSH.

Preview just this part with `mise bootstrap macos defaults apply --dry-run`. Power settings differ
per Mac (desktop vs laptop), so they go in that Mac's `config.local.toml`, for example on the Studio:

```toml
[bootstrap.settings.macos.power]
autorestart = true # come back after a power cut (Remote Control, scheduled tasks)
```

## Shell (zsh, no Oh My Zsh)

- `~/.zshenv` gets one managed block from this repo that sets `ZDOTDIR=~/.config/zsh`.
- `~/.config/zsh/` (`.zshenv`, `.zprofile`, `.zshrc`, `plugins/`) and `~/.config/starship/starship.toml`
  are tracked dotfiles. `STARSHIP_CONFIG` points at the latter.
- Plugins: brew's `zsh-autosuggestions` and `zsh-syntax-highlighting`, plus `extract`, `cp`, `copybuffer`
  and `command-not-found` vendored from Oh My Zsh (MIT, credited in each file).
- PATH: `~/.config/zsh/.zshenv` (read by every zsh) puts mise shims, `~/.local/bin` and `/opt/homebrew/bin`
  first, so scripts and `zsh -c` find mise tools; `.zshrc` runs `mise activate` for interactive shells
  (per-directory versions, `[env]`, aliases). `.zprofile` re-applies PATH after macOS `path_helper`.
  Bash scripts started by launchd don't read zsh files: use `#!/usr/bin/env zsh` or `mise x -- cmd`.
- Aliases live in `[shell_alias]` in `config.toml`. Machine-only tweaks: `~/.config/zsh/local.zsh`
  (keep it out of tracking).
- **CLI tools work together** (all from `config.toml`, nothing in `.zshrc`):
  - `ls` is `lsd` and `cat` is `bat` (`rcat` is the real `/bin/cat`). bat prints plain text when piped,
    so scripts and Claude Code see normal `cat` output.
  - `man` is `batman` (bat-extras): man pages render through bat, and `man` with no argument searches
    every man page with fzf.
  - git diffs go through `delta`, themed with the official Rosé Pine port ([`delta/`](delta), included from
    `~/.gitconfig`) and bat's Rosé Pine syntax themes, dark or Dawn by the terminal background.
    `batdiff` uses delta too. `n`/`N` jump between files.
  - `less` opens archives, folders, PDFs and more through `batpipe` (`LESSOPEN`), in color.
  - `prettybat` formats code before showing it, with global formatters in `[tools]` (prettier, shfmt,
    black, rustfmt) plus `clang-format` from brew. A project's `mise.toml` can pin other versions.
  - fzf lists from the current folder with `fd` (hidden files too, never `.git`); Ctrl-T previews files with bat and folders with `lsd --tree`, Alt-C previews
    the folder tree (Ctrl-/ toggles the preview).
  - ripgrep reads `~/.config/ripgrep/config`, a tracked dotfile (smart case, hidden files, skips `.git/`);
    `batgrep` shows its matches through bat. ripgrep and jq (`JQ_COLORS`) have no official Rosé Pine port,
    so they use the palette by ANSI number, like fzf, and follow the terminal.
  - Also: `jq`, `yq`, and `entr` (used by `batwatch`).

Moving off Oh My Zsh: once `ZDOTDIR` is set, zsh ignores the old `~/.zshrc`. Copy anything personal
from it into `~/.config/zsh/local.zsh`, then `rm -rf ~/.oh-my-zsh ~/.zshrc`.

## Moving packages from Homebrew to mise

On a Mac that already has Homebrew, packages brew installed stay brew-owned (mise sees them and
leaves them alone). To hand them to mise, before the first `mise bootstrap`:

```sh
~/.config/mise/scripts/brew-handover.sh           # dry run: what would be removed
~/.config/mise/scripts/brew-handover.sh --apply   # brew uninstall them, then brew autoremove
mise bootstrap                                     # reinstall them as mise-owned
```

It only touches `brew:`/`brew-cask:` packages declared in `config.toml`, and lists the rest.
Casks keep their data in `~/Library`, but macOS may ask again for app permissions.

## Day to day

Always preview, then apply without prompts. Aliases from `config.toml`:

```sh
mbd    # mise bootstrap --update --dry-run   (pull this repo, preview)
mb     # mise bootstrap --update --yes       (apply, no confirmation prompts)
mbup   # mise bootstrap --update --upgrade --yes   (also upgrade packages and tools)
mise bootstrap status --missing   # anything drifted?
```

`--yes` is per command on purpose. The global `yes = true` setting would also auto-trust any
project's `mise.toml` when you `cd` into a cloned repo, which can run code from it.

Adding a brew app: add a `brew-cask:` line to `config.toml`, run `mb`, commit, and push.
The other Mac picks it up on its next `mb`.

## Commit signing (1Password SSH key)

Every commit and tag on both Macs is signed with **one SSH key shared by both Macs**, kept in
1Password (item "Git signing"). `[bootstrap.settings.git]` in `config.toml` sets `gpg.format = ssh`,
`gpg.ssh.program` (1Password's `op-ssh-sign`), `user.signingkey` (public key) and
`commit.gpgsign` / `tag.gpgsign`. The private key never touches disk: git asks 1Password to sign,
which needs the app unlocked (Touch ID). [`git/allowed_signers`](git/allowed_signers) (linked to
`~/.config/git/allowed_signers`) lets `git log --show-signature` verify locally.

Why one key and not one per Mac: 1Password syncs every key in the vault to every device, so a
per-Mac key would not keep a compromised, unlocked Mac away from the other one. The real
boundary is the 1Password account, and that is where you cut a lost Mac off.

One-time setup (already done if `user.signingkey` in `config.toml` is a real key):

1. 1Password > New Item > SSH Key > Generate (Ed25519), name it "Git signing". A separate key from
   the SSH auth key, so either can be rotated alone. The SSH agent only offers keys from the
   Private vault unless `~/.config/1Password/ssh/agent.toml` (tracked) lists other vaults or
   items: if `ssh -T git@github.com` says "Permission denied", check that file.
2. Copy its public key into `user.signingkey` in `config.toml` and into `git/allowed_signers`.
3. GitHub > Settings > SSH and GPG keys > New SSH key, **Key type: Signing Key**, paste the public key.
4. `mbd`, then `mb`, on each Mac.

Check it on a Mac:

```sh
cd "$(mktemp -d)" && git init -q && git commit --allow-empty -m test   # Touch ID prompt
git log --show-signature -1                    # Good "git" signature
mise bootstrap settings status git             # no drift
```

and push a commit to a branch: GitHub shows it as **Verified**.

**Claude Code.** Commits Claude Code makes on a Mac (desktop app or CLI) go through the same git
config, so they are signed too: 1Password shows its Touch ID prompt and the commit waits for it.
When nobody is at the Mac (a Remote Control or scheduled run), the prompt times out and the commit
fails, so approve it or rerun when you are back. Commits from Claude Cloud envs are unsigned (the
cloud doesn't adopt this config and has no 1Password). **Squash-merge** their PRs: GitHub signs the
squash commit with its own key, so `main` still only gets Verified commits.

### Stolen or compromised Mac

Do these in order, from another device:

1. **Cut off 1Password.** On 1Password.com, open your account's list of authorized devices and deauthorize the Mac.
   Change the 1Password account password (and the Secret Key if the Mac could have exposed it).
   From here on the Mac can't sign, SSH or read secrets, even if it was left unlocked.
2. **GitHub.** Settings > Sessions: sign the Mac out. Settings > SSH and GPG keys: delete the
   signing key and the SSH auth key. Revoke the `GH_TOKEN` in 1Password's Dev vault (fnox) and
   make a new one. Old commits keep their Verified badge: GitHub records it at push time.
3. **Rotate the signing key.** Generate a new SSH key in 1Password, put its public key in
   `user.signingkey` and `git/allowed_signers` (keep the old line in `allowed_signers` if you still
   want old commits to verify locally), add it on GitHub as a Signing Key, commit, then `mb` on the
   remaining Mac. Rotate the SSH auth key the same way and add it on GitHub as an Authentication Key.
4. Lock or erase the Mac from Find My (iCloud.com).

## New project (scaffold tasks)

Global [scaffolding tasks](https://mise.jdx.dev/mise-cookbook/presets.html) in
[`tasks/scaffold/`](tasks/scaffold) start a project in one command, in a new directory or the current one:

```sh
mise run scaffold:go my-api            # also: --module github.com/me/my-api
mise run scaffold:python my-tool       # --version 3.14
mise run scaffold:bun my-app
mise run scaffold:node my-app
mise run scaffold:rust my-cli
mise run scaffold:flutter my_app       # --org com.mycompany --platforms ios,android
```

Every project gets the same layout: a `mise.toml` with its tools pinned to exact versions, a
`.gitignore`, a git repo on `main`, a hello-world with one passing test, and the same tasks:

| Task | Alias | Go | Python (uv) | Bun / Node | Rust | Flutter |
| --- | --- | --- | --- | --- | --- | --- |
| `install` | `i` | `go mod download` | `uv sync --locked` | `bun install` / `npm ci` | `cargo fetch` | `flutter pub get` |
| `dev` | `d` | `go run .` | `uv run <name>` | watch `src/index.ts` | `cargo run` | `flutter run` |
| `test` | `t` | `go test` | `pytest` | `bun test` / `node --test` | `cargo test` | `flutter test` |
| `lint` | `l` | `go vet` | `ruff check` | Biome + `tsc` | `clippy` | `flutter analyze` |
| `fmt` | `f` | `go fmt` | `ruff format` | Biome | `cargo fmt` | `dart format` |
| `build` | `b` | `bin/` | `uv build` | `dist/` | `--release` | `mise run build ios` (or apk, ...) |
| `check` | `c` | lint + test | | | | |

Linters live in the project's lockfile where the ecosystem has one (ruff, Biome, TypeScript).
Re-running a scaffold is safe: it keeps existing files and tasks. Shared helpers are in
`tasks/scaffold/_lib.sh` (not executable, so it is not a task).

## Claude Code

Configured from `config.toml` following [mise's agent docs](https://mise.jdx.dev/agents.html):

- **Tools and `[env]` in every command.** A merge entry puts a `SessionStart` hook into
  `~/.claude/settings.json` (keys in [`claude/settings.json`](claude/settings.json); Claude Code keeps
  owning the rest of the file). It makes Claude Code run `mise hook-env -s zsh` before each command,
  so the agent gets the project's tool versions and `[env]`, and follows `cd` between projects,
  without `mise x --`. Restart Claude Code sessions after the first `mb`.
- **Shared settings.** The same merge entry sets what both Macs share: `model`, `effortLevel`,
  `alwaysThinkingEnabled`, `tui`, `theme`, `env`, the notification flags,
  `enabledPlugins` and `extraKnownMarketplaces`. Objects merge key by key, so a plugin enabled on one Mac only stays
  enabled there; it is only turned off everywhere if `claude/settings.json` sets it to `false`.
  Only plugins wanted in every project belong here. Context7 is a claude.ai connector
  instead (Settings > Connectors, OAuth sign-in), so it follows the account to Claude Code, the
  desktop app, web and mobile with no key. The old context7 plugin is no longer declared here;
  removing the key doesn't turn it off on a Mac that had it (merge leaves it), so uninstall it
  once per Mac with `claude plugin uninstall context7@claude-plugins-official`. Stack-specific ones (superpowers,
  gopls-lsp, grafana-mcp, ...) are enabled in each project's `.claude/settings.json`; superpowers is
  set to `false` here so it stays off globally (a project's own setting wins over this one).
  Keys left out on purpose: `statusLine`, `permissions`, `skipDangerousModePermissionPrompt`,
  `modelSettings` (Claude Code writes it), and everything in `settings.local.json`.
  `env` also sets `DISABLE_AUTOUPDATER=1`, the same choice as `autoUpdates: false` in
  `~/.claude.json`.
- **Global memory.** `~/.claude/CLAUDE.md` (instructions for every project) is a tracked dotfile,
  so it syncs through the private dotfiles origin. It holds the git identity, so it never goes in
  this public repo.
- **Never synced:** `~/.claude.json` (OAuth and app state, user MCP servers), `.credentials.json`,
  `history.jsonl`, `projects/` (sessions, per-project memory). Connectors and synced skills/plugins
  follow the claude.ai account on their own.
- **Rosé Pine.** Two parts, both switched on in `claude/settings.json`. The Claude desktop app is
  themed by a mod, [`claude/mods/rose-pine`](claude/mods/rose-pine) (dark and Dawn, follows the
  app's mode), loaded through `CLAUDE_CODE_PLUGIN_DIRS`; it draws nothing in a terminal. The terminal
  UI uses [`claude/themes/`](claude/themes), linked into `~/.claude/themes`. `theme` selects the dark one and
  doesn't follow light mode: `/theme` switches to Dawn until the next `mb`. Start a new session to see either.
- **Desktop app.** A second merge entry sets the desktop app's shared preferences in
  `~/Library/Application Support/Claude/claude_desktop_config.json` (keys in
  [`claude/desktop.json`](claude/desktop.json)): dictation shortcut, Cowork browser and web search,
  scheduled tasks, keep-awake, Remote Control defaults, and the Code tab's editor (Zed), PR
  defaults and preview options (transcript links and file tabs open in the preview pane). Device ids, folder grants, permission modes and the app's internal flags stay per
  machine. Quit the app before the first `mb` on a new Mac.
- **`~/.claude.json`.** A merge entry sets a few global preferences (`autoConnectIde`,
  `autoUpdates`, `showSpinnerTree`) and the user-scope MCP servers in `~/.claude.json`
  ([`claude/claude.json`](claude/claude.json)); the rest is Claude Code's own state. No keys go
  in it.
- **Secrets (fnox + 1Password).** fnox's global config (`~/.config/fnox/config.toml`, a tracked
  dotfile, since `fnox set` writes to it) maps names to API Credential items in the 1Password
  **Dev** vault; it holds references, never values. Today: `GH_TOKEN`. CLIs get their token per command through wrappers in
  `~/.config/zsh/cli-wrappers.zsh` (`gh() { fnox exec -- gh ...; }`), tracked with the rest of
  `~/.config/zsh` and sourced from its `.zshenv` so Claude Code's non-interactive shells have them too. fnox's daemon caches values in
  memory for 8h, so 1Password asks for Touch ID only now and then. To add a CLI: put its token in
  Dev, add it to `~/.config/fnox/config.toml`, and add one wrapper line. Nothing in bootstrap reads a secret,
  so a fresh Mac never waits on 1Password; before sign-in the wrapped CLI just runs without a token.
  Plan for cloud envs: the same fnox references with `OP_SERVICE_ACCOUNT_TOKEN` (a Dev-only service account). Use a secret only where
  it is needed (`fnox exec -- <command>`, `fnox get NAME`) rather than exporting it into
  every shell. To add one: create the item in Dev and add a line under `[secrets]`.
- **The `mise` skill.** A `post-tools` hook runs `mise skills sync --global`, which links mise's
  built-in skill (docs for the installed mise version) into `~/.claude/skills/mise`.
- **No MCP server.** `mise mcp` exposes tools, tasks and env to clients without a shell. Claude Code
  already runs `mise` directly, so it is left out.

Check in a Claude Code session: `echo $PATH | tr : '\n' | head -3` shows mise install dirs, not only shims.

## Claude Cloud environments

Cloud envs don't adopt this config. Each project's `mise.toml` declares its tools, and
[`cloud/setup.sh`](cloud/setup.sh) installs mise and runs `mise install` per project.
Paste it into the environment's setup script. It installs mise from `mise.run`, or from npm
(`@jdxcode/mise`) when that host is blocked. Tools still download from their own hosts, so the
environment's network policy must allow them (or use the "full" policy).

Secrets: on Macs, the 1Password app and its SSH agent. In cloud, a 1Password service account
(`OP_SERVICE_ACCOUNT_TOKEN`) with fnox, only when a project needs it.
