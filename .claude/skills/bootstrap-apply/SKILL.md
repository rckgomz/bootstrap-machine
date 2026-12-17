---
name: bootstrap-apply
description: Run the safe mise bootstrap loop on a Mac: pull, dry-run, review the diff, apply with --yes, then verify drift. Use before and after any config.toml change, or when asked to bootstrap, sync, or upgrade a machine.
---

# Preview, apply, verify

Bootstrap must be idempotent and is never applied blind. This only runs on the Macs (Studio, Air),
not in a cloud container; there, run the TOML check from CLAUDE.md and hand the commands to Erryk.

## 1. Preview

```sh
mbd            # mise bootstrap --update --dry-run  (fast-forwards ~/.config/mise first)
```

Scope it when the change is narrow (part names from the run order in https://mise.jdx.dev/bootstrap.html):

```sh
mise bootstrap --only packages --dry-run
mise bootstrap --only dotfiles,tools --dry-run
mise bootstrap plan            # declarative diff only: packages, files, services, repos
```

`--update` accepts only a fast-forward of `~/.config/mise`: if the checkout has diverged (local
commits not on `main`), push or rebase them first.

## 2. Review before applying

Stop and ask Erryk if the dry run shows any of:

- writes to `~/.zshrc` or `~/.zprofile` (shell activation is supposed to be off),
- a `[dotfiles]` conflict or anything needing `--force-dotfiles` / `--prune-dotfiles`,
- packages or tools being removed or downgraded,
- something you did not change in this PR.

Otherwise summarize the diff in a few lines.

## 3. Apply

```sh
mb             # mise bootstrap --update --yes
mbup           # same, plus --upgrade for packages and tools (only when asked)
```

Never set the global `yes = true`. A run is not a transaction: if a step fails, earlier steps stay.
Fix the reported failure and run `mb` again.

## 4. Verify

```sh
mise bootstrap status --missing   # exit 0 means no drift
mise dot status                   # tracked dotfiles saved and synced
```

Open a new shell if shell or PATH config changed. If a run wrote to tracked dotfiles by mistake,
`mise dot undo` reverts what the run wrote (dry runs record nothing).
