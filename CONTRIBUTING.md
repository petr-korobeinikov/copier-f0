# Contributing

This repository is the template itself.
It has one branch, `main`, and no hooks or git-flow of its own;
the projects it generates have both.

| Path | Role |
|---|---|
| `copier.yml` | the questions, the task that runs `copier/setup.sh` and the migrations that run on update |
| `versions.yml` | the generated project's tool versions and its SDK's, rendered into `template/` |
| `template/` | everything that becomes the generated project |
| `template/CLAUDE.md`, `template/.claude/rules/`, `template/openspec/config.yaml.jinja` | the process; `copier update` rewrites them in the project |
| `template/.agents/template-skills-lock.json` | the agent skills every project gets, each at its commit and hash; `copier update` rewrites it, and `mise run skills:install` merges it into the project's `skills-lock.json` |
| `template/docs/domain.md`, `template/docs/index.md.jinja`, `template/asset/icon/` | written once; the project keeps its own from then on |
| `copier/setup.sh` | sets the generated project up after `copier copy` |
| `copier/set-skills-aside.mjs`, `copier/bring-skills-back.sh` | on the update that crosses `v2026.12.4`, remove the skills the template no longer names and keep the project's own in the lock |
| `copier/move-project-rules.sh` | on the update that crosses `v2026.12.4`, moves the project's own rules into `.claude/rules/project/` |
| `copier/regenerate-openspec-skills.sh` | writes every OpenSpec workflow skill, from `copier/setup.sh` and after `copier update` |
| `copier/reinstall-tooling.sh` | after `copier update`, reinstalls the toolchain, syncs git-flow's config and rewrites the hooks |
| `.github/` | CI, the release workflow and the action that generates a project for them |
| `.mise/tasks/` | `workflow:check` and `release` |

A rule in `template/.claude/rules/` is named by the gerund of what it holds,
its heading matching the file (`planning.md`, `# Planning`);
another form only where no gerund fits.
A rename moves every reference to it.

Set up the clone once:

```shell
mise trust
mise install
```

## Check a Change

Generate a project from the working tree.
Without `--vcs-ref=HEAD` Copier takes the latest tag instead;
with it, uncommitted changes are included too:

```shell
mise exec -- copier copy --trust --vcs-ref=HEAD . "$(mktemp -d)/f0-check"
```

Copier sets the project up as [Create a Project](README.md#create-a-project) says;
make the first commit, then exercise what the change touches:
the build, the tests, the hooks, the docs site,
and CI through `mise run workflow:check`.
A change to how a project updates is checked
on a project generated before the change and committed,
from the template's clone:

```shell
GIT_CONFIG_COUNT=1 \
  GIT_CONFIG_KEY_0=status.showUntrackedFiles \
  GIT_CONFIG_VALUE_0=normal \
  mise exec -- copier update --trust --skip-answered --vcs-ref=HEAD /absolute/path/to/project
```

## Bump a Tool

A tool's version lives in `versions.yml` alone:
`template/mise.toml.jinja` renders it, and so do the links to its docs
in `template/.claude/rules/tooling.md.jinja`.
It changes together with `template/mise.lock` and `template/.mise/locks/`,
which mise writes;
never edit them by hand:

1. Change the version in `versions.yml`.
2. Generate a project as in [Check a Change](#check-a-change).
3. In the project, lock the new version
   as its `docs/development/toolchain.md` says under Bumping.
4. Copy the project's `mise.lock` and `.mise/locks/` back into `template/`.

The Pythons of ufbt and Zensical,
`ufbt_python_version` and `zensical_python_version`,
are bumped by the same steps.
`flipper_sdk_version` has no lock:
`mise run setup` in the generated project deploys it
and fails if another version stays deployed.

## Change the Skills

`template/.agents/template-skills-lock.json` is written by the skills CLI, never by hand:

1. Generate a project as in [Check a Change](#check-a-change).
2. In the project, run what the change needs:

   ```shell
   mise exec -- skills update -p -y
   mise exec -- skills add petr-korobeinikov/skills --skill <name> --symlink --agent claude-code -y
   mise exec -- skills remove <name> -y
   ```

   `--agent` stays off `skills remove`:
   with it, the CLI keeps the skill and its lock entry
   for any other agent found on the machine that reads `.agents/skills/`.
3. Copy the project's `skills-lock.json` to `template/.agents/template-skills-lock.json`.

On its next `copier update` a project gets the template's skills at the template's commits,
even one the project has updated itself,
and loses a skill the template has dropped;
a skill of the project's own stays at its commit.

## Run CI

`.github/workflows/ci.yml` runs on every push to `main`, on every pull request,
and from `release.yml` on every release tag.
Its jobs are the generated project's `ci.yml`, job by job and step by step,
so a change to the project's `ci.yml` is carried into this one.
Each job:

1. generates a project from the commit under test
   with `.github/actions/generate`;
2. runs the project's job in it.

Run the same jobs locally through act, uncommitted changes included:

```shell
mise run workflow:check
```

It needs a Docker daemon:
colima's socket by default, or whatever `DOCKER_HOST` points at.

## Cut a Release

A release is a signed tag on `main`, named `vYYYY.M.MICRO`:
the year, the month without a leading zero,
and the count of releases cut earlier that month, from 0, as in `v2026.11.0`.
Copier reads the tag as the template's version,
and `copier copy` and `copier update` take the highest one.

Cut one on a clean `main` that matches `origin/main`, once CI has passed on it:

```shell
mise run release
```

The task:

1. regenerates `CHANGELOG.md` with git-cliff;
2. commits it as `chore: release YYYY.M.MICRO`;
3. tags that commit with the next name;
4. pushes the commit and the tag together, or neither.

The tag starts `.github/workflows/release.yml`:
CI runs on the tag, and once it passes,
the GitHub Release is published
with the release's section of the changelog as its notes.
Releases are immutable:
once a Release is published, its tag cannot move,
cannot be deleted while the Release exists,
and its name can never be reused.

## Write a Commit

A commit message is a
[Conventional Commit](https://www.conventionalcommits.org/),
in English:

- the subject alone, in the imperative mood;
- lowercase after the prefix, without a closing period;
- 72 characters at most;
- no line crediting an AI agent or a model.

Commits are signed, and the history of `main` stays linear.
