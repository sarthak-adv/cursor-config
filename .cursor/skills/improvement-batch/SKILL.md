---
name: improvement-batch
description: Group improvement-log.md candidates into a batched team proposal; apply only after contributor approval or PR merge.
disable-model-invocation: true
---

# Improvement Batch Review

## When to use

`improvement-log.md` has several **candidate** entries, or weekly hygiene (`/loop 7d /improvement-batch`).

## Procedure

1. Read `.cursor/improvement-log.md`
2. Collect entries with `Status: candidate` (the stop hook writes `- **Status:** candidate`)
3. Group by theme (scope creep, output mode, hook gaps, etc.)
4. Propose **one consolidated generic change per group** — no product/domain-specific rules
5. Present for team approval
6. On approval: edit `.cursor/` files, append **CHANGELOG**, mark candidates `applied` or `rejected`
7. Prefer a **PR** so all contributors see config changes

## Rules

- Never auto-apply without explicit approval in the session
- Archive old `applied` entries to `improvement-log-archive.md` when log exceeds ~200 lines
