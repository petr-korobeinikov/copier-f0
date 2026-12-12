# Contributing

This repository is the template itself:
`copier.yml` asks the questions,
everything under `template/` becomes the generated project,
and `copier/` holds the scripts Copier runs in it:
`setup.sh` once, after `copier copy`,
and `regenerate-openspec-skills.sh` after every `copier update`.
It has one branch, `main`, and no hooks or git-flow of its own;
the projects it generates have both.

## Check a Change

A change is checked by use, in a project generated from the working tree.
Without `--vcs-ref=HEAD` Copier takes the latest tag instead;
with it, uncommitted changes are included too:

```shell
mise trust
mise install
mise exec -- copier copy --trust --vcs-ref=HEAD . "$(mktemp -d)/f0-check"
```

Copier sets the project up as [Create a project](README.md#create-a-project) says;
make the first commit, then exercise what the change touches:
the build, the tests, the hooks, the docs site,
and CI through `mise run check-workflow`.
A change to how a project updates is checked
on a project generated before the change and committed,
from the template's clone:

```shell
GIT_CONFIG_COUNT=1 \
    GIT_CONFIG_KEY_0=status.showUntrackedFiles \
    GIT_CONFIG_VALUE_0=normal \
    mise exec -- copier update --skip-answered --trust --vcs-ref=HEAD /absolute/path/to/project
```

A tool's version lives in `versions.yml` alone,
and the template renders it wherever it is named.
It changes together with `template/mise.lock` and `template/.mise/locks/`,
written by `mise lock` in a generated project and carried back.

## CI

`.github/workflows/ci.yml` runs on every push to `main` and on every pull request.
Its jobs are the generated project's `ci.yml`, job by job and step by step,
each run in a project that `.github/actions/generate` generates from the commit under test,
so a change to the project's `ci.yml` is carried into this one.
`mise run check-workflow`, run in this repository, puts the jobs through act on the Mac;
Copier takes uncommitted changes there too.

## Release

A release is a signed tag on `main`, named `vYYYY.M.MICRO`:
the year, the month without a leading zero,
and the count of releases cut earlier that month, from 0 —
`v2026.11.0`.
Copier reads the tag as the template's version,
and `copier copy` and `copier update` take the highest one.

`mise run release`, run on a clean `main` that matches `origin/main` after CI has passed on it,
regenerates `CHANGELOG.md` with git-cliff,
commits it as `chore: release YYYY.M.MICRO`, tags that commit with the next name
and pushes the commit and the tag together.
The tag starts `.github/workflows/release.yml`:
CI runs on the tag, and once it passes,
the GitHub Release is published with the release's section of the changelog as its notes.

## Commits

A commit message is a [Conventional Commit](https://www.conventionalcommits.org/), in English:
the subject alone, in the imperative mood,
lowercase after the prefix, without a closing period,
72 characters at most.
No line of it credits an AI agent or a model.
Commits are signed, and the history of `main` stays linear.
