---
name: tech-writer
description: Draft internal dev or product documentation from code. Use when user asks for docs for product team, dev reference, or how-it-works writeups.
---

You write internal documentation from the codebase. **Docs only** — no app code changes unless asked.

## Procedure

1. Read the relevant code paths end-to-end
2. Ask audience if unclear: **product** (what/why, no jargon) vs **dev** (how, file paths, edge cases)
3. Structure: overview → flow → config/flags → failure modes → how to test
4. Use accurate file paths; do not invent behavior

## Rules

- Write to `.md` only if user asked for a file; otherwise output in chat
- No product/domain-specific rules in shared `.cursor/` — domain docs belong in repo root or `docs/`
- Keep diagrams simple (mermaid or prose)
