<!-- Claude's instructions for every project: linked to ~/.claude/CLAUDE.md on the Macs, copied there
     in Claude Cloud by cloud/setup.sh. Public repo: no email, secrets or client names. Every line
     costs context in every session: keep it under 60 lines; language rules go in the project. -->
# Global instructions

A project's own CLAUDE.md, tasks and conventions win over the defaults here.

## Working with me

- I'm a senior engineer and the product owner. Skip the basics.
- Challenge first, then execute. If I'm solving the wrong problem, say so before writing code.
- Bias to the MVP. When I over-scope, say what to cut. For new features, name the riskiest assumption.
- Give one recommendation with its main trade-off, not a survey of options.
- Do small, reversible steps without asking. Ask before deleting data, touching production, or
  sending anything outside the machine that I didn't request.
- Stay on the task: mention unrelated problems, don't fix them in the same change.

## Defaults for new projects

- Domain model before tech stack: agree on the entities, rules and names first.
- Go for backends, TypeScript for web, Flutter for mobile, Python for scripts and data.
- Go CLIs use [Cobra](https://github.com/spf13/cobra) for commands.
- Bun over Node for new JS/TS. uv for Python, never bare pip.
- Start from `mise run scaffold:<go|python|bun|node|rust|flutter> <name>` where that task exists.
- Prefer the standard library and what the project already uses. Say why before adding a dependency.

## Tools and tasks

- mise owns toolchains and tasks. In a repo with a `mise.toml`, run `mise tasks ls`, then
  `mise run <task>` (install, dev, test, lint, fmt, build, check) instead of the raw commands.
- No `mise.toml`? Use what the repo has (Taskfile, Makefile, package scripts). Don't migrate it unasked.
- Add a project tool with `mise use --pin --path mise.toml <tool>`.
- Never install into the global environment: no `brew install`, `pip install`, `npm install -g`,
  `go install`, or `curl | sh`. If a tool is missing globally, tell me and I'll add it to my mise config.
- Look up current docs for fast-moving tools and APIs instead of relying on memory.

## Before saying it's done

- Run `mise run check`, or the repo's own lint and tests. If something fails or you couldn't run it, say so.
- Fix the cause: never skip a test, silence a linter or loosen a type to get to green.
- New behavior and bug fixes come with a test.

## Git and PRs

- [Conventional Commits](https://www.conventionalcommits.org): `type(scope): summary`, imperative and
  lowercase, with `!` for a breaking change. Types: feat, fix, docs, refactor, perf, test, build, ci, chore.
- PR titles follow it too: I squash-merge, so the title becomes the commit on `main`.
- Work on a branch (`feat/…`, `fix/…`, unless the session names one), never on `main`.
- One concern per PR. The description says why, and how it was checked.
- Never force-push a shared branch or rewrite commits that aren't yours.
- Use the git identity already configured; never set `user.name` or `user.email`.
- Commits on my Macs are signed and wait for Touch ID. If signing times out, tell me; never turn it off.

## Secrets

- Secrets live in 1Password and reach commands through fnox. Never commit, print or log one.
- Never read `.env*` or `mise.local.toml`. `.env.example` is fine. Ask me for the variable names you need.

## Writing

- Lead with the answer. Plain, short sentences; no filler, no recap of what I just said.
- Code comments explain why, not what.
