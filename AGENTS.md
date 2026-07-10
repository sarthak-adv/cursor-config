# Agents — cursor-team-config

Which agent to use for what. Shared by all contributors. **Generic and stack-agnostic.**

> Philosophy: `.cursor/rules/ponytail.mdc`
> Policy: `.cursor/rules/cursor-shared-config.mdc` — generic team config only

---

## Quick picker

```text
ASK                                    → AGENT
──────────────────────────────────────────────────────────────────
How does X work? / trace / explain     → flow-explainer      (/explain)
Fix bug / minimal change               → minimal-fixer
Map duplicate blocks before edit       → path-mapper → minimal-fixer
Login / OTP / SSO / SAML / session     → auth-debugger
Explain PR #NNNNN                      → pr-explainer
curl / test this API                   → api-tester            (/api-curl)
Background job / worker / enqueue      → background-job-tracer
Refactor / simplify / clean up (plan)  → refactor-scout
Docs for product or dev team           → tech-writer
```

**Chain when needed:** `path-mapper` → `minimal-fixer` | `flow-explainer` → `minimal-fixer` (explain first, then fix).

---

## Shipped agents (`.cursor/agents/`)

### Read-only / diagnose

| Agent | Job |
|-------|-----|
| **flow-explainer** | End-to-end flow trace, file:line citations, no writes |
| **pr-explainer** | Plain-language PR summary from the full diff |
| **auth-debugger** | Login, OTP, SSO/SAML, session, and token flow tracing |
| **background-job-tracer** | Enqueue → handler chain for any background-job system |
| **refactor-scout** | Smallest refactor plan, no edits until approved |
| **path-mapper** | Map all code paths for a pattern before fixing duplicates |

### Implement

| Agent | Job |
|-------|-----|
| **minimal-fixer** | Root cause, grep callers, smallest correct diff |

### Test

| Agent | Job |
|-------|-----|
| **api-tester** | Copy-paste curl/smoke-test commands from routes and params |

### Docs

| Agent | Job |
|-------|-----|
| **tech-writer** | Product or dev docs straight from the code |

Invoke by name — *"Use the auth-debugger agent to…"* — or let Cursor auto-delegate from each file's `description`.

---

## Built-in agents (Cursor platform — not shipped here)

| Agent | Use for |
|-------|---------|
| **explore** | Broad, read-only codebase search |
| **bugbot** | Pre-merge local-diff review |
| **ci-investigator** | Diagnose a failing CI check on a PR |
| **security-review** | Security review of local changes |
| **shell** | git/gh/terminal operations |

---

## Rules (auto-loaded)

| Rule | When |
|------|------|
| `ponytail.mdc` | Always — lazy senior-dev mode |
| `cursor-shared-config.mdc` | Always — keep shared config generic |
| `output-intent.mdc` | Always — honor the user's mode |
| `cost-impact-lite.mdc` | Always — gated cost-impact preamble |

**Protected:** `ponytail.mdc` — change deliberately, via PR.

---

## Slash commands

| Command | Agent / skill |
|---------|----------------|
| `/explain` | flow-explainer |
| `/api-curl` | api-tester |
| `/retro` | retro skill — session review, propose diffs |
| `/improvement-batch` | batch-review the improvement log |

---

## Hooks & self-improving loop

| Hook | Does |
|------|------|
| **git-guard** | Asks before destructive git (`push --force`, `reset --hard`, `clean -f`) |
| **capture-friction** | Session end → note corrections in your local `improvement-log.md` |

Loop: hook/`/retro` → your local `improvement-log.md` (gitignored) → `/improvement-batch` → PR → CHANGELOG. See [`README.md`](README.md).

---

## Default session flow

1. **Mode** — explain vs implement vs plan-only (`output-intent`)
2. **Trace** — flow-explainer / path-mapper / auth-debugger / background-job-tracer as needed
3. **Implement** — minimal-fixer, ponytail ladder
4. **Verify** — what to test; no commit unless asked

---

## Adding agents

Only universally useful, stack-agnostic agents belong here. For domain agents, see [`docs/writing-a-custom-agent.md`](docs/writing-a-custom-agent.md) and keep them in your own repo.
