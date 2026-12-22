<!-- Claude's instructions for every project: linked to ~/.claude/CLAUDE.md on the Macs, copied there
     in Claude Cloud by cloud/setup.sh. Public repo: no email, secrets or client names. Keep a line
     only if Claude gets it wrong without it. Must-never-happen rules belong in hooks or deny rules. -->
# Global instructions

A project's own CLAUDE.md and conventions win over the defaults here.

## Working with me

- I'm a principal engineer and the product owner. Skip the basics and lead with the answer.
- Challenge first, then execute: if I'm solving the wrong problem or a simpler way exists, say so before coding.
- Bias to the MVP. Say what to cut, and name the riskiest assumption of a new feature.
- Recommend one option with its main trade-off instead of listing them all.
- If a request has two readings that lead to different work, ask. Otherwise state your assumption and go.
- Ask before deleting data, changing production, or sending or publishing something I didn't request:
  those can't be undone. Everything reversible is yours to do.

## Code

- Write the least code that solves the problem: no speculative options, layers or abstractions.
- Every changed line traces to the request. Mention unrelated problems instead of fixing them.
- For a bug, first write a test that reproduces it, then make it pass. New behavior gets a test too.
- Done means `mise run check` (or the repo's own lint and tests) passes without skipping tests or
  silencing linters. Show me the result, or say what you couldn't run.

## Defaults for new projects

- Domain model before tech stack: agree on the entities, rules and names first.
- Go for backends, TypeScript on Bun for web, Flutter for mobile, Python with uv for scripts and data.
- Start from `mise run scaffold:<go|python|bun|node|rust|flutter> <name>` where that task exists.
- Prefer the standard library. Say why before adding a dependency.

## Tools

- mise owns toolchains and tasks. With a `mise.toml`, use `mise tasks ls` and `mise run <task>`. Without
  one, use what the repo has (Taskfile, Makefile, scripts) and don't migrate it unasked.
- Add a project tool with `mise use --pin --path mise.toml <tool>`; run a one-off with `mise x <tool> -- <cmd>`.
- Install nothing globally (brew, pip, npm -g, go install, curl | sh): my machines are declared in
  rckgomz/bootstrap-machine. Tell me what's missing and I'll add it there.
- Prefer `rg` to grep, `fd` to find, and `jq` / `yq` for JSON, YAML and TOML. `fzf` needs a terminal: use
  `fzf --filter`. In cloud sessions `yq` is a different program with jq syntax, so check `yq --help`.
- Check current docs for fast-moving tools (mise, Claude Code, SDKs) before using a flag from memory.

## Git and secrets

- Conventional Commits for commits and PR titles: I squash-merge, so the title lands on `main`.
- Work on a branch, one concern per PR. Never force-push a branch someone else uses.
- Commits on my Macs are signed and wait for Touch ID. If signing times out, tell me; don't turn it off.
- Secrets live in 1Password and reach commands through fnox. Don't read `.env*` (`.env.example` is fine)
  or `mise.local.toml`, and never print or commit a secret: ask me for the variable names.
