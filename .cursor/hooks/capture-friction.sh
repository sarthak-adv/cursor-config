#!/usr/bin/env bash
# Team stop hook — append friction candidates to improvement-log (never auto-edit rules)
set -euo pipefail

LOG=".cursor/improvement-log.md"
TS=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
input=$(cat)

# Pass input to Python via env var (avoids heredoc shell injection from conv_id).
export HOOK_INPUT="$input"

conv_id=""
transcript_path=""

if command -v python3 >/dev/null 2>&1; then
  conv_id=$(python3 <<'PY'
import os, json
try:
    d = json.loads(os.environ.get("HOOK_INPUT", "") or "{}")
    print(d.get("conversation_id") or d.get("conversationId") or d.get("session_id") or "")
except Exception:
    print("")
PY
) || true

  if [ -n "$conv_id" ]; then
    export CONV_ID="$conv_id"
    transcript_path=$(python3 <<'PY'
import glob, os
conv_id = os.environ.get("CONV_ID", "")
home = os.path.expanduser("~")
# Safe glob: conv_id is a UUID-ish string; glob does not execute it.
pattern = os.path.join(home, ".cursor", "projects", "*", "agent-transcripts", conv_id, conv_id + ".jsonl")
matches = sorted(glob.glob(pattern), key=os.path.getmtime, reverse=True)
print(matches[0] if matches else "")
PY
) || true
  fi
fi

candidates=""
if [ -n "$transcript_path" ] && [ -f "$transcript_path" ]; then
  export TRANSCRIPT_PATH="$transcript_path"
  candidates=$(python3 <<'PY'
import os, json, re

path = os.environ.get("TRANSCRIPT_PATH", "")
pat = re.compile(r"don't|do not|stop|wrong|instead|actually|just give|minimal|revert|not what|do not make|don't build", re.I)
found = []

def extract_text(o):
    """Read text from message.content (list of parts) OR top-level content (string)."""
    msg = o.get("message") or {}
    content = msg.get("content")
    if isinstance(content, list):
        return "".join(p.get("text", "") for p in content if isinstance(p, dict) and p.get("type") == "text")
    if isinstance(content, str):
        return content
    # Some transcripts put text directly on the row.
    top = o.get("content")
    if isinstance(top, str):
        return top
    if isinstance(top, list):
        return "".join(p.get("text", "") for p in top if isinstance(p, dict) and p.get("type") == "text")
    return ""

with open(path) as f:
    for line in f:
        try:
            o = json.loads(line)
        except json.JSONDecodeError:
            continue
        if o.get("role") != "user":
            continue
        text = extract_text(o)
        if not text:
            continue
        if "<user_query>" in text:
            text = text.split("<user_query>", 1)[-1].split("</user_query>", 1)[0]
        text = re.sub(r"<[^>]+>", "", text).strip()
        if len(text) < 12:
            continue
        # Skip meta/audit boilerplate (false positives)
        if len(text) > 350 and ("Self-Audit" in text or "Do NOT make any file changes yet" in text):
            continue
        if pat.search(text):
            found.append(text[:220].replace("\n", " "))
for m in found[-3:]:
    print(f"- **User correction:** {m}")
PY
) || true
fi

{
  echo ""
  echo "## ${TS} — session ${conv_id:-unknown}"
  echo "- **Status:** candidate"
  if [ -n "$candidates" ]; then
    echo "$candidates"
  else
    echo "- **Note:** No correction patterns in transcript (or transcript unavailable on this machine). Run \`/retro\` for manual review."
  fi
  echo ""
} >> "$LOG"

exit 0
