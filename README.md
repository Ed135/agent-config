# claude-config

My global coding-agent setup, built for Claude Code and shared with OpenCode and GitHub Copilot CLI. Lives in `~/.claude`: CLAUDE.md, settings, status line, hooks, output styles, and skills.

The repo lives directly in `~/.claude`. `.gitignore` is an allowlist, so sessions, history, caches, plugins, and project memory never get committed.

## What's in here

```
CLAUDE.md                 global rules for every session
settings.json             model, effort, theme, output style, hooks, status line, plugins
statusline.sh             status line: model, tokens, context %, 5h rate limit
hooks/                    SessionStart hooks: herdr-agent-state.sh, i-have-adhd.sh
output-styles/            caveman.md
skills/                   global skills (table below)
docs/harness/             pstack adapter doc that some pstack skills link to
```

### Settings at a glance

| Setting | Value |
| --- | --- |
| Model / effort | `opus` / `medium` |
| Output style | `caveman`: short answers, code and paths kept exact |
| Auto-compact window | `180000` tokens |
| Plugins | `frontend-design@claude-plugins-official` |
| Hooks | SessionStart: herdr hook (no-op unless `HERDR_ENV=1`); `i-have-adhd.sh` injects the ADHD ruleset into every session |

### CLAUDE.md rules

- No Claude session ID or session URL in PRs, PR comments, or commit messages.

### Skills

Invoke with `/<name>` or let Claude pick them up from the description.

**Mine / tooling**

| Skill | What it does |
| --- | --- |
| `ponytail` | Laziest solution that works: YAGNI, stdlib first, minimal diffs. |
| `delegation-matrix` | Decide where work runs (inline, subagent, Herdr tab) and with which model/effort. |
| `herdr` | Control Herdr panes, tabs, and agents. Only when Herdr is mentioned. |
| `i-have-adhd` | ADHD-friendly output: next action first, numbered steps, state restated, no tangents. Always on via hook; say "stop adhd mode" to pause. From [ayghri/i-have-adhd](https://github.com/ayghri/i-have-adhd) (MIT). |
| `agent-device` | Control iOS, tvOS, macOS and Android apps on devices/simulators: snapshot, tap, type, scroll. Needs the `agent-device` CLI (`npm i -g agent-device`). From Callstack's [agent-device](https://github.com/callstackincubator/agent-device) npm package (v0.12.9, MIT). |
| `dogfood` | Exploratory mobile QA with agent-device: bug hunt an iOS/Android app, write a report with screenshots and repro steps. Same source as `agent-device`. |
| `agent-browser` | Browser automation CLI: navigate, fill forms, screenshot, scrape, test web apps. |

**Cherry-picked from [pstack](https://github.com/cursor/plugins/tree/main/pstack) (MIT)**

| Skill | What it does |
| --- | --- |
| `blast-radius` | Before shipping, find what a change could break beyond the diff and prove it's safe by running code. |
| `interrogate` | Adversarial review: try to break a change or design, find blind spots. |
| `swarm` | Fan out N parallel workers and merge their results into one report. |
| `correct` | Find mistakes agents keep repeating in a repo and make them impossible (types, lint, test). |
| `how` | How does X work, code walkthroughs, where should this live. |
| `why` | Why it works this way: design rationale, regressions, postmortems, with citations. |
| `unslop` | Cut AI tells from writing. |
| `principle-fix-root-causes` | When debugging, fix where it first went wrong, not where it shows. |
| `principle-prove-it-works` | Verify against the real artifact before saying done. |
| `principle-attack-the-premise` | When fixes sharing one assumption keep failing, test the assumption. |

pstack notes: `swarm` defaults workers to Opus (high effort, fast mode) because `~/.cursor/rules/pstack-models.mdc` doesn't exist, so it can burn tokens. `interrogate`, `how`, and `swarm` read `docs/harness/claude-code.md` to map Cursor tool names to Claude Code.

Not tracked: `skills/synced/` (skills synced from claude.ai, per account).

## Other agents

Skills use the open `SKILL.md` format, so they work beyond Claude Code.

| Agent | Skills | Global rules | Setup |
| --- | --- | --- | --- |
| Claude Code | `~/.claude/skills` | `~/.claude/CLAUDE.md` | none |
| OpenCode | reads `~/.claude/skills` natively | `~/.config/opencode/AGENTS.md`; falls back to `~/.claude/CLAUDE.md` only if that file doesn't exist | none |
| GitHub Copilot CLI | `~/.copilot/skills` | `~/.copilot/copilot-instructions.md` | `./link-agents.sh` symlinks both to this repo |

Claude Code only: `settings.json`, `statusline.sh`, `hooks/` (including always-on ADHD mode), and `output-styles/` (caveman).

## Set up a new machine

```bash
cd ~/.claude   # run claude once first if it doesn't exist
git init -b main
git remote add origin git@github.com:Ed135/claude-config.git
git fetch origin
git checkout -f main   # overwrites local copies of tracked files
```

Then install the plugin: `/plugin install frontend-design@claude-plugins-official`. `statusline.sh` needs `jq` and `bc`. Run `~/.claude/link-agents.sh` to share skills and rules with Copilot CLI.

## Sync

```bash
cd ~/.claude && git pull                                         # get changes
cd ~/.claude && git add -A && git commit -m "..." && git push    # share changes
```

## Adding a skill

Drop a folder with a `SKILL.md` into `skills/`, then commit. It's picked up by new sessions on every synced machine.
