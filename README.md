# copier-f0

[![ci](https://github.com/petr-korobeinikov/copier-f0/actions/workflows/ci.yml/badge.svg)](https://github.com/petr-korobeinikov/copier-f0/actions/workflows/ci.yml)
[![release](https://img.shields.io/github/v/release/petr-korobeinikov/copier-f0)](https://github.com/petr-korobeinikov/copier-f0/releases/latest)
[![license](https://img.shields.io/github/license/petr-korobeinikov/copier-f0)](LICENSE)

A [Copier](https://copier.readthedocs.io/) template
for a Flipper Zero app,
developed spec-driven on [OpenSpec](https://github.com/Fission-AI/OpenSpec)
and driven through Claude Code.

> [!CAUTION]
> **Not for vibe coders.**
>
> This template is a poor fit if you:
>
> - build an app from one-shot prompts;
> - pile the whole app into a single file for fun;
> - ship code you do not understand.
>
> Its rules are strict:
>
> - a change that changes a spec is planned as an OpenSpec change before its code is written;
> - the plan is reviewed before any code;
> - nothing is committed before its diff is reviewed.
>
> If reading what the model wrote sounds like a chore, look elsewhere.

## Features

| Part | In the generated project |
|---|---|
| App | a C app built by [ufbt](https://github.com/flipperdevices/flipperzero-ufbt) against a pinned Flipper SDK, host tests, clang-tidy |
| CLion | the compilation database, run configurations and a debug profile for the device |
| OpenSpec | the CLI and Claude Code's `openspec` and `openspec-*` skills; no other AI tool |
| Rules | `.claude/rules/` for how a session works; `openspec/config.yaml` for the artifacts; `docs/domain.md` for the domain, which `CLAUDE.md` imports |
| Toolchain | ufbt, Node, uv, the OpenSpec CLI, the skills CLI, Zensical, git-flow-next, prek and the rest, pinned by [mise](https://mise.jdx.dev) in `mise.toml` and `mise.lock` |
| Branches | git-flow, classic model: `main` and `develop`; feature and bugfix branches squash onto `develop` |
| Hooks | [prek](https://prek.j178.dev/): file hygiene, shellcheck, OpenSpec validation, the docs site's strict build, a commit subject of 72 characters at most, Conventional Commits, a message of the subject alone |
| Docs | a [Zensical](https://zensical.org/) site built from `docs/` and published on GitHub Pages |
| CI and release | GitHub Actions, run locally through act; `mise run release` cuts a `MAJOR.MINOR` release, and its tag prepares the Flipper Apps Catalog submission |
| Agent skills | `dependency-audit`, `git-flow-next`, `mise-strict`, `sembr` and `vcs-identity-check` from [petr-korobeinikov/skills](https://github.com/petr-korobeinikov/skills), pinned in `.agents/template-skills-lock.json` and merged into `skills-lock.json`, kept in `.agents/skills/`, linked into `.claude/skills/` and not committed |

## Requirements

macOS and [mise](https://mise.jdx.dev).
mise installs everything else, Copier included.

## Create a Project

Clone this repository, which pins Copier:

```shell
git clone https://github.com/petr-korobeinikov/copier-f0.git
cd copier-f0
mise trust
mise install
```

Generate the project:

```shell
mise exec -- copier copy --trust gh:petr-korobeinikov/copier-f0 ../f0-my-app
```

Copier asks about the app and its license,
then runs `copier/setup.sh` in the new project.
The script installs the toolchain, the agent skills and every OpenSpec workflow skill,
sets up git with git-flow and the hooks,
and deploys the pinned Flipper SDK with the app built on it.
`--trust` is what lets Copier run it;
[SECURITY.md](SECURITY.md#what-generating-runs) lists every command it runs.
If a step fails, the script prints the commands that finish the setup by hand.
If you pick Other as the license, add your own `LICENSE` file.

Make the first commit:

```shell
cd ../f0-my-app
git add -A
git commit -m "chore: generate from copier-f0"
```

The commit lands on `develop`.

## Update a Project

Commit everything in the project first.
Then, in the template's clone:

```shell
git pull
mise install
GIT_CONFIG_COUNT=1 \
  GIT_CONFIG_KEY_0=status.showUntrackedFiles \
  GIT_CONFIG_VALUE_0=normal \
  mise exec -- copier update --trust --skip-answered "$(cd ../f0-my-app && pwd -P)"
```

Copier asks only new questions,
and after the merge it rewrites the OpenSpec skills in the project,
reinstalls the toolchain, git-flow's config and the hooks
and brings the agent skills in line with the template's.

When a file the project changed conflicts with the template,
Copier leaves `<<<<<<<` markers in it and the update stops before rewriting the skills.
Resolve the conflicts by hand, as the hooks won't commit the markers,
commit, and run the same `copier update` again:
it rewrites the skills this time.

The template owns `CLAUDE.md`, its rules in `.claude/rules/`, `openspec/config.yaml`
and its skills in `.agents/template-skills-lock.json`:
an update rewrites them, so a project keeps its own rules in `.claude/rules/project/`.
A project that edited `CLAUDE.md` before the rules moved out of it
gets one conflict there and moves its lines into that folder.

The update that crosses `v2026.12.4` leaves of petr-korobeinikov/skills
only the skills the template names;
those from other sources stay.

Check the project and commit:

```shell
cd ../f0-my-app
mise install
mise run workflow:check
git add -A
git commit -m "chore: update from copier-f0"
```

`mise run workflow:check` runs the project's CI locally.

<details>
<summary>Why the update command is so long</summary>

- Copier takes the new template from GitHub;
  the clone only gives it Copier's pinned version.
- Copier refuses to rewrite the OpenSpec skills and the hooks without `--trust`;
  `copier/setup.sh` runs only on `copier copy`.
- Copier fails on a path with `..`, so the path is made absolute.
- Where git's `status.showUntrackedFiles` is `all`,
  each ignored file of the project becomes an argument of Copier's call to git,
  and the SDK's files alone overflow the system's argument limit;
  the `GIT_CONFIG_*` variables turn it back to `normal` for this run.

</details>

## Contributing and Security

- [CONTRIBUTING.md](CONTRIBUTING.md): how to check a change, CI and releases.
- [SECURITY.md](SECURITY.md):
  how to report a vulnerability and what generating runs.

## License

[MIT](LICENSE).
