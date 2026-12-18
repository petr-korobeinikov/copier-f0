#!/bin/sh
# https://copier.readthedocs.io/en/stable/configuring/#migrations

# The hooks carry the path of the prek that wrote them, so an update that bumps prek rewrites them.
set -eu

skip_nested() {
  [ -z "$(git rev-parse --show-prefix)" ] && return
  echo "update: the project sits inside another repository — git-flow and the hooks left as they are." >&2
  exit 0
}

skip_nested
mise install
mise exec -- git flow config sync
mise exec -- prek install
