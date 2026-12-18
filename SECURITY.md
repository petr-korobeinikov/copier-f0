# Security Policy

## Supported Versions

Only the latest release of the template receives security fixes.
A generated project takes a fix with `copier update`,
as [Update a Project](README.md#update-a-project) shows.

## Reporting a Vulnerability

Report a vulnerability privately
through GitHub's [private vulnerability reporting][report];
do not open a public issue.

This covers the template and what it puts into a generated project:
the toolchain setup, the hooks, CI and the release.
The generated project's own policy is its `SECURITY.md`.

Expect a first response within a few days.
This is a personal project,
so fixes are best-effort.

[report]: https://github.com/petr-korobeinikov/copier-f0/security/advisories/new

## What Generating Runs

The template uses a task and migrations, features Copier calls unsafe,
so `copier copy` and `copier update` need `--trust`.
The migrations run once each, in the project, after each `copier update`:
`copier/regenerate-openspec-skills.sh`,
then `copier/reinstall-tooling.sh` with `mise install`, `git flow config sync` and `prek install`,
which rewrites the hooks for the prek the update pinned,
then `mise run skills:install`,
which merges the template's skills into `skills-lock.json`
and deletes the skills it has stopped naming.
The task runs `copier/setup.sh` once, in the new project, on `copier copy` only.
The script runs, in order:

| Step | What it does |
|---|---|
| `mise trust`, `mise install` | installs the tools pinned in the project's `mise.lock` |
| `mise run skills:install` | writes `skills-lock.json` from the template's `.agents/template-skills-lock.json` and installs the skills of `petr-korobeinikov/skills` it pins by commit and content hash; the `skills` CLI is pinned in `mise.toml` |
| `copier/regenerate-openspec-skills.sh` | runs `openspec init --tools claude --scope project` against a throwaway global config, writing every OpenSpec workflow skill and their links into the project |
| `git init` | creates the repository |
| `mise run setup` | sets up git-flow from `.gitflow`, writes the `pre-commit` and `commit-msg` hooks, and deploys the Flipper SDK under `sandbox-exec` |

If a step fails,
the script stops and prints the commands that finish the setup by hand;
generation still succeeds.
A failed skills install only warns,
and the script goes on.
In a subdirectory of another repository
the script stops before `git init` and touches neither that repository nor its hooks.

## Dependency Security Posture

- Every tool is pinned in `mise.toml` and `mise.lock`.
- Copier installs from the dependency graph committed in `.mise/locks/`,
  every package pinned by its hash, into a venv of its own on a private Python;
  so do ufbt and Zensical in a generated project.
- A bump is audited and lands as a change of its own.
