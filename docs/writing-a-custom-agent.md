# Writing a custom agent

This kit ships only **universally useful, stack-agnostic** agents. Your domain knowledge — your queue system, your admin panel, your billing pipeline, your specific auth vendor — does not belong in the shared kit. It belongs in **your repo's** `.cursor/agents/`. This guide shows how to write a good one.

## Anatomy of an agent file

An agent is a Markdown file in `.cursor/agents/<name>.md` with YAML frontmatter:

```markdown
---
name: my-agent
description: One sentence: what it does + when to use it. This drives auto-delegation — be specific.
---

You <do the thing>. <Scope: read-only / docs only / edits>.

## Procedure
1. ...

## Output format
...

## Rules
- ...
```

### Frontmatter fields

| Field | Purpose |
|-------|---------|
| `name` | kebab-case, matches the filename. Used to invoke by name. |
| `description` | **The most important field.** Cursor uses it to auto-delegate. Name the trigger ("Use when the user…") and the scope. |
| `disable-model-invocation` | `true` = only runs via slash command or explicit ask; never auto-delegated. Use for review/meta skills. |

### The when-to-use trigger

Write the `description` so a human (and the model) can decide "is this the right agent?" in one read:

- Good — "Debug login, OTP, SSO/SAML, session, and token flows. Use for sign-in, verification, or session/token issues."
- Bad — "Helps with auth." (too vague — over-triggers or under-triggers)

### Read-only vs. edit scope

State the scope explicitly in the first line. Readers trust it:

- **Read-only** — "Read-only — no file writes unless the user explicitly asks." Use for explain/trace/plan agents. Prevents drive-by edits.
- **Docs only** — "Docs only — no app code changes unless asked."
- **Edit** — "You fix …" with a minimal-diff constraint. Reserve for agents that should change code.

Keep the scope **narrow**. An agent that "explains, fixes, refactors, and writes docs" will do all of them badly. One job per agent.

## How to keep it narrow

1. **One job.** If the procedure has two unrelated goals, split into two agents.
2. **Name the entry points concretely** (file/dir patterns) so the agent reads real code instead of guessing.
3. **Trace before edit.** For debug agents, require reading the path end-to-end first.
4. **Cite evidence.** Require `file:line` citations — it keeps the agent honest.
5. **No product assumptions in shared kit agents.** Domain assumptions belong *here*, in your repo's agent, not in the kit.

## A worked (fictional) example

This is a **made-up** teaching example. `pdf-invoice-parser` is not a real product — it illustrates structure only.

```markdown
---
name: pdf-invoice-parser
description: Parse a PDF invoice and extract line items into a normalized record. Use when the user uploads an invoice PDF or asks to extract invoice fields. Read-only extraction; no source-code edits.
---

You extract structured data from PDF invoices. **Read-only** — you parse input PDFs and return records; you do not modify application source.

## Procedure
1. Locate the input PDF path the user named.
2. Read the PDF (text layer first; fall back to OCR only if the text layer is empty).
3. Extract: vendor, invoice number, date, currency, line items (description, qty, unit price, total), totals.
4. Validate totals: sum(line items) == subtotal; subtotal + tax == total. Flag mismatches.
5. Return a normalized JSON record + a human-readable summary.

## Output format
```json
{ "vendor": "...", "invoice_number": "...", "lines": [ ... ], "total": ... }
```
Plus a one-line confidence note and any validation mismatches.

## Rules
- Do not guess fields that are missing from the PDF — omit them and note the gap.
- Cite the page number for each extracted field.
- Never write to the application source tree; output records only.
```

## When to put an agent in your repo vs. the kit

| Belongs in **your repo** | Belongs in the **kit** |
|--------------------------|------------------------|
| Names your product, vendor, queue, or DB | Works for any stack |
| Encodes domain flow (checkout, billing, fulfillment) | Generic workflow (explain, fix, trace, plan) |
| References internal paths/config | References only standard concepts (routes, jobs, handlers) |

When in doubt: if another team using a totally different stack couldn't use it as-is, it belongs in your repo.
