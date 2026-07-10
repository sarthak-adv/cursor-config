# Setup

## Requirements

- Cursor (IDE or CLI)
- `bash` and `python3` on `PATH` (used by hooks)
- `git` and (optional) `gh` for PR commands

## Install into a repo

From the repo you want to configure:

```bash
path/to/cursor-team-config/install.sh .
```

`install.sh`:

- copies `.cursor/` (rules, agents, commands, skills, hooks, `hooks.json`, `improvement-log.example.md`) into the target;
- if the target already has a `.cursor/`, does a **per-file merge**: new files are added, existing files are **skipped** and listed for manual review (nothing is overwritten without consent);
- copies the kit's `AGENTS.md` to `<target>/.cursor/AGENTS.md` if the target doesn't already have one, so the agent picker auto-loads;
- seeds your personal `.cursor/improvement-log.md` from the example template if absent;
- makes hook scripts executable;
- writes what it did to `<target>/.cursor/.install-log.txt`.

## After install

1. Restart Cursor so `hooks.json` is picked up.
2. Verify hooks are executable: `chmod +x .cursor/hooks/*.sh` (the kit stores them executable; some filesystems lose the bit on copy).
3. Open `AGENTS.md` for the agent picker.

## Personal vs shared

- **Shared (commit these):** everything in `.cursor/` except `improvement-log.md`. Changes go through PR.
- **Personal (gitignored):** `.cursor/improvement-log.md` — your own friction log. The kit's `.gitignore` excludes it.

## Customizing

- Edit rules under `.cursor/rules/`. `ponytail.mdc` is the kit's core philosophy — change deliberately.
- Add domain agents under `.cursor/agents/` (see [`docs/writing-a-custom-agent.md`](docs/writing-a-custom-agent.md)).
- Tune the `git-guard` matcher in `.cursor/hooks.json` if your team uses other destructive commands.

## Uninstall

Remove the `.cursor/` entries this kit added (`.install-log.txt` lists them), or restore from git. The kit never modifies files outside `.cursor/`.
