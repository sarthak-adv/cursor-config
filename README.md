# cursor-team-config

A generic, drop-in `.cursor/` configuration kit for teams using Cursor. It ships a small set of stack-agnostic rules, subagents, slash commands, skills, and hooks that make agent sessions safer and more consistent — plus a self-improving loop that turns everyday friction into reviewed config PRs.

## Why

Agent sessions drift: scope creep, guessed code, destructive git commands, lost corrections. This kit enforces a few cheap, universal guardrails (lazy-by-default coding, output-intent detection, cost-impact gating, shared-config policy) and gives every contributor the same agent picker, the same `/retro` → `/improvement-batch` loop, and a git guard that asks before destructive ops. Nothing here is tied to a specific company, product, or stack — install it into any repo.

## 30-second install

```bash
git clone <your-fork-url> cursor-team-config
cd your-repo
../cursor-team-config/install.sh .
```

`install.sh` copies `.cursor/` into your repo and, if you already have a `.cursor/`, offers a per-file merge instead of overwriting. See [`SETUP.md`](SETUP.md) for details, then restart Cursor so hooks load.

## What's inside

- **Rules** (auto-loaded) — `ponytail` (lazy senior-dev mode), `output-intent` (honor the user's mode), `cost-impact-lite` (gated preamble), `cursor-shared-config` (keep shared config generic).
- **Agents** — 9 narrow subagents: `flow-explainer`, `minimal-fixer`, `path-mapper`, `pr-explainer`, `api-tester`, `refactor-scout`, `tech-writer`, `auth-debugger`, `background-job-tracer`. See [`AGENTS.md`](AGENTS.md) for the full picker.
- **Commands / Skills** — `/explain`, `/api-curl`, `/retro`, `/improvement-batch`.
- **Hooks** — `git-guard` (asks before destructive git) + `capture-friction` (appends session corrections to your local improvement log).

## The self-improving loop

```
stop hook ──▶ .cursor/improvement-log.md   (personal, gitignored)
   │
   ▼
/retro ──────▶ propose generic rule/skill/hook diffs (never auto-applied)
   │
   ▼
/improvement-batch ─▶ approve ─▶ PR ─▶ CHANGELOG
```

1. At the end of each session, the `stop` hook scans the transcript for corrections ("don't", "revert", "minimal", …) and appends them to your **personal** `.cursor/improvement-log.md` (gitignored — each contributor keeps their own).
2. Run `/retro` to turn those into concrete, generic config diffs.
3. Run `/improvement-batch` to group candidates, review, and merge via PR.

Only generic, stack-agnostic changes belong in this kit. Domain knowledge lives in your repo's own docs, not here.

## Adding your own agents

This kit ships only universally useful agents. For domain-specific agents (your queue system, your admin panel, your billing pipeline), write your own — see [`docs/writing-a-custom-agent.md`](docs/writing-a-custom-agent.md) for the anatomy of a good agent and a worked toy example.

## License

MIT — see [`LICENSE`](LICENSE). Replace the copyright holder placeholder before publishing your fork.
