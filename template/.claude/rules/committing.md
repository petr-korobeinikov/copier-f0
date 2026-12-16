# Committing and releasing

The `commit-msg` hooks in `prek.toml` hold a message to Conventional Commits,
a subject of 72 characters at most, and nothing after the subject.
What they do not check:

- the scope names the area of code or the tracker's task id —
  `feat(catalog): …`, `fix(PROJ-32): …` —
  and is left out only where nothing narrower than the whole project fits,
  as in `chore: release 0.1`;
- the subject is in English, in the imperative mood, lowercase after the prefix,
  without a closing period, and 50 characters where it can be.

A commit message is its subject alone: no body, no trailers.

A release is named by a counter, `MAJOR.MINOR`:
the first is `0.1`, and each one after it raises `MINOR` by one, or `MAJOR` by one with `MINOR` back at `0`.
A `.fap` stores only these two numbers,
and the Flipper Apps Catalog takes an update only under a higher version,
so a third part would go unseen.
`mise run release 0.1`, run on a clean `develop`, cuts the release whole:
it starts `release/0.1`, makes the commit `chore: release 0.1`, the branch's last,
finishes the branch and pushes `main`, `develop` and the tag atomically.
The tag is `v` followed by the name —
`v0.1`, put by the finish, as `tagPrefix` is `v` in `.gitflow`.
`fap_version` in `application.fam` carries the name, never the `v`,
and is set by that commit,
which also regenerates `CHANGELOG.md` with git-cliff
and puts the release's section on top of `.catalog/changelog.md`;
nothing else writes either file.
