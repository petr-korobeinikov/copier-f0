#!/bin/sh
# https://copier.readthedocs.io/en/stable/configuring/#migrations

# Without mise: a conflict may sit in mise.toml or mise.lock.
set -eu

lock=$(git rev-parse --git-path copier-skills-lock.json)
if [ -e "$lock" ]; then
  mv "$lock" skills-lock.json
  git reset --quiet -- skills-lock.json
fi
