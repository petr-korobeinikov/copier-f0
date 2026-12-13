#!/bin/sh
# https://copier.readthedocs.io/en/stable/configuring/#migrations

# Writes every OpenSpec workflow skill into the project, whatever the machine's global OpenSpec profile.
set -eu

isolate_config() {
  config_home=$(mktemp -d)
  trap 'rm -rf "$config_home"' EXIT
}

write_profile() {
  mkdir "$config_home/openspec"
  cat >"$config_home/openspec/config.json" <<'JSON'
{
  "profile": "custom",
  "workflows": [
    "propose",
    "explore",
    "new",
    "continue",
    "apply",
    "update",
    "ff",
    "sync",
    "archive",
    "bulk-archive",
    "verify",
    "onboard"
  ]
}
JSON
}

init_openspec() {
  mise exec -- env XDG_CONFIG_HOME="$config_home" openspec init \
    --tools claude \
    --scope project \
    --force \
    --profile custom \
    --no-animation
}

isolate_config
write_profile
init_openspec
