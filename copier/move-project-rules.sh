#!/bin/sh
# https://copier.readthedocs.io/en/stable/configuring/#migrations

# A project's own rules used to lie beside the template's, as project-*.md.
set -eu

move_rule() {
  target="project/${1#project-}"
  if [ -e "$target" ]; then
    echo "update: .claude/rules/$target exists — $1 left where it is." >&2
    return
  fi
  mkdir -p project
  mv "$1" "$target"
}

cd .claude/rules
for rule in project-*.md; do
  [ -e "$rule" ] || continue
  move_rule "$rule"
done
