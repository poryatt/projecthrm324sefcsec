#!/bin/sh
# Install UI/UX Pro Max for OpenCode using the repository's official CLI.
# Default: project scope in the current directory.
# Options: --global, --force, --help

set -eu

AI_TARGET="opencode"
GLOBAL_FLAG=""
FORCE_FLAG=""

usage() {
  cat <<'EOF'
Usage:
  sh install-ui-ux-pro-max-opencode.sh [--global] [--force]

Options:
  --global  Install for the current user, not just this project.
  --force   Replace/update an existing installation when supported.
  -h        Show this help.

Default:
  Installs UI/UX Pro Max into the current project's OpenCode skill directory.

Example:
  cd /home/project
  sh install-ui-ux-pro-max-opencode.sh
EOF
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --global) GLOBAL_FLAG="--global" ;;
    --force) FORCE_FLAG="--force" ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
  shift
done

if ! command -v node >/dev/null 2>&1; then
  echo "ERROR: Node.js is not installed or not in PATH." >&2
  echo "Install Node.js first, then rerun this script." >&2
  exit 1
fi

if ! command -v npm >/dev/null 2>&1; then
  echo "ERROR: npm is not installed or not in PATH." >&2
  echo "This installer uses the official ui-ux-pro-max-cli npm package." >&2
  echo "Install a compatible npm distribution first, then rerun." >&2
  exit 1
fi

echo "==> Node: $(node --version)"
echo "==> npm:  $(npm --version)"
echo "==> Installing/updating the official UI/UX Pro Max CLI..."

npm install --global ui-ux-pro-max-cli

if ! command -v uipro >/dev/null 2>&1; then
  echo "ERROR: npm completed, but 'uipro' is not in PATH." >&2
  echo "Check your npm global bin directory and PATH, then rerun." >&2
  exit 1
fi

echo "==> Installing UI/UX Pro Max for OpenCode..."
# Keep arguments explicit: never auto-detect a different coding assistant.
uipro init --ai "$AI_TARGET" $GLOBAL_FLAG $FORCE_FLAG

echo
echo "==> Installation command completed."
echo "Restart OpenCode or start a new session so it discovers the skill."
echo
echo "In OpenCode, ask it to explicitly load and use:"
echo "@ui-ux-pro-max"
echo
echo "Then ask it to audit the existing UI before changing anything."
