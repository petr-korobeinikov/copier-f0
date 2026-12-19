#!/bin/sh
# https://copier.readthedocs.io/en/stable/configuring/#tasks

# Best-effort: an environment that cannot finish the setup gets a warning, not a failed generation.
set -u

warn() {
  echo "setup: $1 — automatic setup skipped." >&2
  cat >&2 <<'EOF'
setup: finish it with:
  mise trust
  mise install
  git init
  mise run setup
setup: after the first commit, `copier update` writes the OpenSpec skills.
EOF
  exit 0
}

skip() {
  echo "setup: $1 — git-flow, the hooks, the Flipper SDK and the agent skills skipped." >&2
  exit 0
}

require_mise() {
  command -v mise >/dev/null 2>&1 || warn "mise not found on PATH"
}

install_toolchain() {
  mise trust >/dev/null 2>&1 || warn "mise trust failed"
  mise install || warn "mise install failed"
}

regenerate_openspec_skills() {
  sh "$(dirname "$0")/regenerate-openspec-skills.sh" || warn "OpenSpec skills regeneration failed"
}

init_git() {
  if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    [ -z "$(git rev-parse --show-prefix)" ] || skip "the project sits inside another repository"
  else
    git init -q || warn "git init failed"
  fi
}

# git-flow, the prek hooks, the pinned Flipper SDK and the agent skills, as in every fresh clone.
run_setup() {
  mise run setup || warn "mise run setup failed"
}

require_mise
install_toolchain
regenerate_openspec_skills
init_git
run_setup

echo "setup: OpenSpec (Claude-only, every workflow) + git-flow-next + prek + the Flipper SDK + the agent skills initialized."
