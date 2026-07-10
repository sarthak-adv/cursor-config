# Contributing

This kit is **universally useful, stack-agnostic** Cursor team config. Contributions are welcome via PR.

## What belongs here

- Workflow rules (output mode, minimal scope, cost-impact gating, shared-config policy).
- Generic, stack-agnostic agents (fix, explain, trace, PR, API testing, auth-protocol tracing, background-job tracing, docs, refactor planning).
- Hooks that improve safety or capture friction (git guard, correction capture).
- Skills/commands for the self-improving loop (`/retro`, `/improvement-batch`).
- Documentation and `install.sh` improvements.

## What does NOT belong here

- Anything tied to a specific company, product, client, or internal tool.
- Domain knowledge: your queue system, your admin panel, your billing, fulfillment, or data pipelines, your specific database engine. These belong in **your repo's** docs or your own `.cursor/agents/`, not in this kit — even as "examples".
- Personal workflow overrides (per-developer task-tracker gates, individual preferences).
- Rules that only make sense for one stack (e.g. a framework-specific controller convention).

If something is too specific to generalize cleanly, **cut it** rather than keep a watered-down version.

## Ground rules

- **Generic only.** No company, product, vendor, or internal-tool names — not even in example files. Use `{{PLACEHOLDER}}` tokens for values a team must fill in.
- **Smallest correct diff.** Follow `ponytail` (the kit's own rule applies to work on the kit).
- **No new dependencies** unless strictly necessary.
- **All `.cursor/` changes via PR** so every contributor sees them.
- **Add a CHANGELOG** line in `.cursor/improvement-log.example.md` (or your local log) for behavioral changes.

## Adding an agent

Ship only universally useful agents here. For domain agents, follow [`docs/writing-a-custom-agent.md`](docs/writing-a-custom-agent.md) and keep them in your own repo. A good kit agent has: a narrow `description` (for auto-delegation), a clear read-only vs. edit scope, and no product-specific assumptions.

## Review checklist (maintainers)

- [ ] No proper nouns / vendor names / internal URLs anywhere in the diff.
- [ ] Stack-agnostic (works across languages/frameworks, or clearly generalizes the concept).
- [ ] Smallest useful diff; no unrequested abstractions.
- [ ] If a rule/agent is too specific, it was cut — not watered down.
- [ ] LICENSE copyright placeholder still intact (or updated by a maintainer on fork).
