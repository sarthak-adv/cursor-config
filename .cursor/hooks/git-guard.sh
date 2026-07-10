#!/usr/bin/env bash
# Team hook — block destructive git commands unless contributor approves in UI
# Fail-closed: if we cannot parse the command, ask (matcher already confirmed it is risky).
set -euo pipefail

input=$(cat)

# Parse command via python; fall back to raw input so grep still sees it.
command="$input"
if command -v python3 >/dev/null 2>&1; then
  parsed=$(echo "$input" | python3 -c "
import sys, json
try:
    d = json.load(sys.stdin)
    print(d.get('command') or '')
except Exception:
    print('')
" 2>/dev/null || true)
  if [ -n "$parsed" ]; then
    command="$parsed"
  fi
fi

# Match -f / --force with a portable boundary (POSIX class, no \b which BSD grep lacks).
# Catches bare -f at end, compound commands (cd x; git push -f), etc.
# Boundary = non-alnum/non-hyphen/underscore char or end of line, so -f isn't confused with -foo.
if echo "$command" | grep -qE 'git[[:space:]]+push[[:space:]]+[^|;&]*(-f([^[:alnum:]_-]|$)|--force([^[:alnum:]_-]|$))|git[[:space:]]+reset[[:space:]]+--hard|git[[:space:]]+clean[[:space:]]+-f'; then
  cat <<'EOF'
{
  "permission": "ask",
  "user_message": "Destructive git command flagged. Please confirm before running.",
  "agent_message": "Project hook blocked automatic execution of a potentially destructive git command."
}
EOF
  exit 0
fi

# Matcher already restricted to risky git, but if we reach here the command did
# not actually match the destructive pattern. Allow normal git commands through.
echo '{ "permission": "allow" }'
exit 0
