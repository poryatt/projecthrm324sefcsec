#!/bin/sh
# Curated UI/UX skill stack for OpenCode from sickn33/agentic-awesome-skills.
# No Node.js or npm required. Git is the only dependency.
#
# Default: project scope -> .opencode/skills/
# Optional: --global -> ~/.config/opencode/skills/
# Optional: --force  -> replace installed copies (keep dated backups).

set -eu

REPO_URL="https://github.com/sickn33/agentic-awesome-skills.git"
BRANCH="main"
SCOPE="project"
FORCE=0

usage() {
  cat <<'EOF'
Usage:
  sh install-ui-ux-core-skills-opencode.sh [--project] [--global] [--force]

Options:
  --project  Install for the current project (default).
  --global   Install for the current user across projects.
  --force    Replace existing copies; dated backups are kept in .backup/.
  -h, --help Show this help.

Examples:
  cd /home/project
  sh install-ui-ux-core-skills-opencode.sh
  sh install-ui-ux-core-skills-opencode.sh --global
  sh install-ui-ux-core-skills-opencode.sh --force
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
  echo "ERROR: Git is required." >&2
  echo "On Alpine Linux run: apk add git" >&2
  exit 1
fi

if [ "$SCOPE" = "global" ]; then
  CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
  DEST="$CONFIG_HOME/opencode/skills"
else
  DEST="$(pwd)/.opencode/skills"
fi

TMP_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/aas-uiux.XXXXXX")"
cleanup() {
  rm -rf "$TMP_ROOT"
}
trap cleanup EXIT HUP INT TERM

CHECKOUT="$TMP_ROOT/repo"

echo "==> Fetching the current repository branch: $BRANCH"
git clone --depth 1 --filter=blob:none --sparse --branch "$BRANCH" "$REPO_URL" "$CHECKOUT"

# Curated set: UX reasoning, design direction, layout, visual system,
# accessibility, UI states, implementation, and redesign of existing apps.
git -C "$CHECKOUT" sparse-checkout set \
  skills/ckw-design \
  skills/design-thinking \
  skills/design-ux \
  skills/design-spatial \
  skills/design-system \
  skills/ui-ux-pro-max \
  skills/frontend-design \
  skills/redesign-existing-projects \
  skills/better-layout \
  skills/better-typography \
  skills/better-colors \
  skills/better-ui \
  skills/better-accessibility \
  plugins/agentic-bundle-web-app/skills/ui-states

# Source path | OpenCode skill ID
SKILL_MAP='
skills/ckw-design|ckw-design
skills/design-thinking|design-thinking
skills/design-ux|design-ux
skills/design-spatial|design-spatial
skills/design-system|design-system
skills/ui-ux-pro-max|ui-ux-pro-max
skills/frontend-design|frontend-design
skills/redesign-existing-projects|redesign-existing-projects
skills/better-layout|better-layout
skills/better-typography|better-typography
skills/better-colors|better-colors
skills/better-ui|better-ui
skills/better-accessibility|better-accessibility
plugins/agentic-bundle-web-app/skills/ui-states|ui-states
'

echo "==> Validating every selected skill before installation..."
MISSING=""
while IFS='|' read -r SOURCE_REL SKILL_ID; do
  [ -n "$SOURCE_REL" ] || continue
  if [ ! -s "$CHECKOUT/$SOURCE_REL/SKILL.md" ]; then
    MISSING="${MISSING}
  - $SKILL_ID ($SOURCE_REL)"
  fi
done <<EOF
$SKILL_MAP
EOF

if [ -n "$MISSING" ]; then
  echo "ERROR: Some selected skills are missing from the current upstream branch:"
  printf '%s\n' "$MISSING"
  echo "No skills were installed. Check the repository structure before retrying." >&2
  exit 1
fi

mkdir -p "$DEST"
INSTALLED=0
SKIPPED=0
BACKED_UP=0
STAMP="$(date +%Y%m%d-%H%M%S)"

while IFS='|' read -r SOURCE_REL SKILL_ID; do
  [ -n "$SOURCE_REL" ] || continue

  SOURCE="$CHECKOUT/$SOURCE_REL"
  TARGET="$DEST/$SKILL_ID"

  if [ -e "$TARGET" ] && [ "$FORCE" -ne 1 ]; then
    echo "SKIP: $SKILL_ID already exists (use --force to update)."
    SKIPPED=$((SKIPPED + 1))
    continue
  fi

  if [ -e "$TARGET" ]; then
    BACKUP_DIR="$DEST/.backup"
    mkdir -p "$BACKUP_DIR"
    mv "$TARGET" "$BACKUP_DIR/${SKILL_ID}-${STAMP}"
    BACKED_UP=$((BACKED_UP + 1))
    echo "BACKUP: $SKILL_ID -> $BACKUP_DIR/${SKILL_ID}-${STAMP}"
  fi

  cp -R "$SOURCE" "$TARGET"

  if [ ! -s "$TARGET/SKILL.md" ]; then
    echo "ERROR: Installed SKILL.md is missing or empty: $TARGET/SKILL.md" >&2
    exit 1
  fi

  echo "INSTALLED: $SKILL_ID"
  INSTALLED=$((INSTALLED + 1))
done <<EOF
$SKILL_MAP
EOF

echo
echo "==> Final verification"
VERIFY_FAILED=0
while IFS='|' read -r SOURCE_REL SKILL_ID; do
  [ -n "$SOURCE_REL" ] || continue
  if [ -s "$DEST/$SKILL_ID/SKILL.md" ]; then
    printf 'OK  %s\n' "$SKILL_ID"
  else
    printf 'FAIL %s\n' "$SKILL_ID"
    VERIFY_FAILED=1
  fi
done <<EOF
$SKILL_MAP
EOF

echo
echo "Destination: $DEST"
echo "Installed: $INSTALLED | Already present: $SKIPPED | Backed up: $BACKED_UP"

if [ "$VERIFY_FAILED" -ne 0 ]; then
  echo "ERROR: One or more skills failed verification." >&2
  exit 1
fi

echo
echo "Installation completed. Restart OpenCode or start a new session."
echo "This script does not install Node.js, npm, or any frontend dependencies."
echo
echo "Recommended skill invocation for a full UI/UX audit:"
cat <<'EOF'
@ckw-design @design-thinking @design-ux @design-spatial @design-system
@ui-ux-pro-max @better-layout @better-typography @better-colors
@better-ui @better-accessibility @ui-states @frontend-design
@redesign-existing-projects

Do not load every skill blindly for every task. Select the skills relevant to
the current phase, read their complete SKILL.md files and required local
references, then report which ones were actually used.
EOF
