#!/usr/bin/env bash
# install.sh — install the cursor-team-config .cursor/ kit into a target repo.
#
# Usage:
#   ./install.sh /path/to/repo
#   ./install.sh .          # from inside the repo you want to configure
#
# Behavior:
#   - Copies .cursor/ into <target>/.cursor/.
#   - If <target>/.cursor/ already exists, does a PER-FILE merge:
#       * new files are added,
#       * existing files are SKIPPED and listed for manual review (never overwritten).
#   - Copies the kit's AGENTS.md to <target>/.cursor/AGENTS.md if the target has none.
#   - Seeds <target>/.cursor/improvement-log.md from the example template if absent.
#   - chmod +x the hook scripts.
#   - Writes what it did to <target>/.cursor/.install-log.txt.
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: install.sh <target-repo-path>

  ./install.sh /path/to/repo
  ./install.sh .        # configure the current repo
EOF
}

TARGET="${1:-}"
[ -z "$TARGET" ] && { usage; exit 1; }

# Resolve to an absolute path (must already exist).
TARGET="$(cd "$TARGET" 2>/dev/null && pwd)" || {
  echo "install.sh: target path not found: $1" >&2
  exit 1
}

# Kit root = directory containing this script.
KIT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
KIT_CURSOR="$KIT/.cursor"

[ -d "$KIT_CURSOR" ] || {
  echo "install.sh: kit .cursor/ not found at $KIT_CURSOR" >&2
  exit 1
}

DEST_CURSOR="$TARGET/.cursor"
LOG="$DEST_CURSOR/.install-log.txt"
mkdir -p "$DEST_CURSOR"
: > "$LOG"

ADDED=()
SKIPPED=()

# merge_file <kit_file> — copy a single file, never overwrite an existing one.
merge_file() {
  local src="$1"
  local relpath="${src#$KIT_CURSOR/}"
  local dst="$DEST_CURSOR/$relpath"
  if [ -e "$dst" ]; then
    SKIPPED+=("$relpath")
  else
    mkdir -p "$(dirname "$dst")"
    cp "$src" "$dst"
    ADDED+=("$relpath")
  fi
}

# Walk every regular file under the kit's .cursor/.
while IFS= read -r -d '' f; do
  merge_file "$f"
done < <(find "$KIT_CURSOR" -type f -print0)

# Ship the agent picker into the target's .cursor/ so it auto-loads (if absent).
if [ -f "$KIT/AGENTS.md" ] && [ ! -f "$DEST_CURSOR/AGENTS.md" ]; then
  cp "$KIT/AGENTS.md" "$DEST_CURSOR/AGENTS.md"
  ADDED+=("AGENTS.md  (agent picker — auto-loads in Cursor)")
fi

# Seed a personal improvement log from the example template (never overwrite).
if [ ! -f "$DEST_CURSOR/improvement-log.md" ] && [ -f "$DEST_CURSOR/improvement-log.example.md" ]; then
  cp "$DEST_CURSOR/improvement-log.example.md" "$DEST_CURSOR/improvement-log.md"
  ADDED+=("improvement-log.md  (seeded from example — personal, gitignored)")
fi

# Make hook scripts executable.
if [ -d "$DEST_CURSOR/hooks" ]; then
  chmod +x "$DEST_CURSOR"/hooks/*.sh 2>/dev/null || true
fi

# Report.
{
  echo "cursor-team-config install — $(date -u +%Y-%m-%dT%H:%M:%SZ)"
  echo "Target: $TARGET"
  echo
  echo "Added (new):"
  if [ "${#ADDED[@]}" -gt 0 ]; then
    for f in "${ADDED[@]}"; do echo "  + $f"; done
  else
    echo "  (none)"
  fi
  echo
  echo "Skipped (already existed — review manually if you want the kit's version):"
  if [ "${#SKIPPED[@]}" -gt 0 ]; then
    for f in "${SKIPPED[@]}"; do echo "  = $f"; done
  else
    echo "  (none)"
  fi
  echo
  echo "Next: restart Cursor so hooks.json loads. See SETUP.md."
} | tee "$LOG"

echo
echo "Done. ${#ADDED[@]} file(s) added, ${#SKIPPED[@]} skipped. Log: $LOG"
