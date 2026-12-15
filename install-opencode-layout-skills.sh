#!/bin/sh
# Install a focused layout/UI skill set from sickn33/agentic-awesome-skills for OpenCode.
# Default: project scope (.opencode/skills) in the current directory.
# Optional: --global installs into ~/.config/opencode/skills
# Optional: --force replaces existing installed skill directories.

set -eu

REPO_URL="https://github.com/sickn33/agentic-awesome-skills.git"
BRANCH="main"
SCOPE="project"
FORCE=0

SKILLS="
better-layout
design-spatial
ckw-design
design-system
unslop-ui
better-typography
better-ui
better-accessibility
design-taste-frontend
redesign-existing-projects
"

usage() {
  cat <<'EOF'
Usage:
  sh install-opencode-layout-skills.sh [--project] [--global] [--force]

Options:
  --project  Install into .opencode/skills in the current directory (default).
  --global   Install into ~/.config/opencode/skills for the current user.
  --force    Replace existing skill directories.
  -h, --help Show this help.

Examples:
  cd /home/project
  sh install-opencode-layout-skills.sh
  sh install-opencode-layout-skills.sh --global
EOF
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --project) SCOPE="project" ;;
    --global) SCOPE="global" ;;
    --force) FORCE=1 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
  shift
done

if ! command -v git >/dev/null 2>&1; then
  echo "ERROR: git is required. On Alpine run: apk add git" >&2
  exit 1
fi

if [ "$SCOPE" = "global" ]; then
  CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
  DEST="$CONFIG_HOME/opencode/skills"
else
  PROJECT_ROOT="$(pwd)"
  DEST="$PROJECT_ROOT/.opencode/skills"
fi

mkdir -p "$DEST"
TMP_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/aas-layout-skills.XXXXXX")"
cleanup() {
  rm -rf "$TMP_ROOT"
}
trap cleanup EXIT HUP INT TERM

CHECKOUT="$TMP_ROOT/repo"

echo "==> Fetching selected skill folders from $REPO_URL"
git clone --depth 1 --filter=blob:none --sparse --branch "$BRANCH" "$REPO_URL" "$CHECKOUT"

git -C "$CHECKOUT" sparse-checkout set \
  skills/better-layout \
  skills/design-spatial \
  skills/ckw-design \
  skills/design-system \
  skills/unslop-ui \
  skills/better-typography \
  skills/better-ui \
  skills/better-accessibility \
  skills/design-taste-frontend \
  skills/redesign-existing-projects

INSTALLED=0
SKIPPED=0
MISSING=0

for SKILL in $SKILLS; do
  SOURCE="$CHECKOUT/skills/$SKILL"
  TARGET="$DEST/$SKILL"

  if [ ! -f "$SOURCE/SKILL.md" ]; then
    echo "WARN: '$SKILL' not found in repository layout; skipping."
    MISSING=$((MISSING + 1))
    continue
  fi

  if [ -e "$TARGET" ] && [ "$FORCE" -ne 1 ]; then
    echo "SKIP: $TARGET already exists (use --force to replace)."
    SKIPPED=$((SKIPPED + 1))
    continue
  fi

  if [ -e "$TARGET" ]; then
    BACKUP="$TMP_ROOT/backup-$SKILL"
    mv "$TARGET" "$BACKUP"
  fi

  mkdir -p "$TARGET"
  cp -R "$SOURCE/." "$TARGET/"

  if [ ! -s "$TARGET/SKILL.md" ]; then
    echo "ERROR: copied SKILL.md is empty for '$SKILL'." >&2
    exit 1
  fi

  echo "INSTALLED: $SKILL"
  INSTALLED=$((INSTALLED + 1))
done

echo
echo "==> Verification"
for SKILL in $SKILLS; do
  if [ -s "$DEST/$SKILL/SKILL.md" ]; then
    printf 'OK  %s\n' "$SKILL"
  fi
done

echo
echo "Installation destination: $DEST"
echo "Installed: $INSTALLED | Already existed: $SKIPPED | Missing upstream: $MISSING"

if [ "$SCOPE" = "project" ]; then
  echo
  echo "OpenCode should discover these project skills automatically."
  echo "Run OpenCode from this project directory, then start a new session."
else
  echo
  echo "OpenCode should discover these user-level skills automatically."
  echo "Start a new OpenCode session."
fi

echo
echo "Suggested prompt after installation:"
cat <<'EOF'
Before changing the UI, explicitly load and use these skills:
@ckw-design @better-layout @design-spatial @design-system @unslop-ui
@better-typography @better-ui @better-accessibility
@design-taste-frontend @redesign-existing-projects

First inspect the existing application and report the current layout problems.
Then propose a layout plan for the Persian RTL HRM dashboard.
Do not change backend logic, database schema, routes, authentication, or business rules.
Preserve the existing stack and Vazirmatn as the primary font.
Implement only after presenting the plan, then verify desktop, tablet, and mobile layouts,
RTL mirroring, overflow, alignment, spacing, and long Persian labels.
EOF
