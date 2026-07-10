---
name: retro
description: Review session transcript for corrections and friction; propose generic rule/skill/hook diffs for team PR. Never auto-apply.
disable-model-invocation: true
---

# Session Retrospective (/retro)

## Goal

Find where the contributor corrected the agent or repeated an instruction — propose **generic** config changes for a team PR.

## Procedure

1. Read the current session transcript, or locate it under `~/.cursor/projects/*/agent-transcripts/<id>/<id>.jsonl`
2. Flag friction: "don't", "wrong", "revert", "minimal", "just give", "instead", "don't build", scope creep
3. For each item, propose **one** change — must be **generic** (workflow, safety, tooling). No product/domain-specific rules.
4. Output per item:

```markdown
### Friction: <one line>
**Evidence:** <quote or session id>
**Proposal:** Update `<path>`
```diff
...
```
**Status:** awaiting PR approval
```

5. **Never** apply changes in-session — open a PR or ask the contributor to approve first

## Append to log

Append a summary to `.cursor/improvement-log.md` under `## Candidates`.
