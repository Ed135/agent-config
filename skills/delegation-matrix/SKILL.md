---
name: delegation-matrix
description: "Decide where a piece of work runs (inline, subagent via Agent tool, or a Claude Code session in a new Herdr tab/worktree that reports back) and which model/effort it gets. Use before spawning any subagent or child session, when a brief would be long, when the work wants its own subagents, or when the user asks to farm work out in Herdr. Herdr route needs HERDR_ENV=1."
---

# Delegation matrix

Parent (you) keeps context and owns the plan. Children get a self-contained brief and push a report back. Parent never polls.

## Route

| Signal | Inline | Subagent | Herdr child |
| --- | --- | --- | --- |
| Needs conversation context | yes | brief it | brief it |
| Brief | n/a | under ~40 lines | long, file-backed |
| Own subagents / fan-out, builds, devices, dialogs | no | no | yes |
| Edits code | small | avoid (or `isolation: worktree`) | yes, own worktree |
| Runtime | minutes | under ~15 min | long, multi-turn |
| Output | used now | one short summary | report file + ping |

- Default inline. Delegate only to save parent context or run in parallel.
- Parallel Herdr children only when files don't overlap.
- User decisions get asked first, never handed to a child.

## Model + effort

Effort is never above `medium`.

| Work | Model | Effort |
| --- | --- | --- |
| Very simple: lookups, file search, renames, running a script, summarising logs | `haiku` | `low` |
| Non-technical: docs, copy, release notes, plans in prose | `sonnet` | `medium` |
| Everything else: code, debugging, review, design | `opus` | `medium` |

- Subagent: pass `model` and `effort` on the Agent call.
- Herdr child: `herdr agent start ... -- --model <model> --effort <effort>`.
- Unsure between two rows → take the higher model, not higher effort.

## Launch a Herdr child

`test "${HERDR_ENV:-}" = 1` or fall back to a subagent/inline and say so. Load the `herdr` skill for command details; parse IDs from the JSON output.

1. **Name parent**: `herdr agent get "$HERDR_PANE_ID"`; if unnamed, `herdr agent rename "$HERDR_PANE_ID" lead-<slug>`.
2. **Brief** at `~/.claude/herdr-briefs/<task>/brief.md` (outside repos; avoids CLI line limit): goal, scope, out-of-scope, acceptance commands, relevant facts/decisions from this conversation, commit rules + branch, and the report-back block.
3. **Location** (take root pane id from result; save the tab id or workspace id to `~/.claude/herdr-briefs/<task>/ids` for cleanup):
   - code: `herdr worktree create --cwd "$PWD" --branch <task> --label <task> --no-focus`
   - read-only: `herdr tab create --cwd "$PWD" --label <task> --no-focus`
4. **Start**: `herdr agent start <task> --kind claude --pane <pane-id> -- --model <model> --effort <effort>`
5. **Hand over**: `herdr agent prompt <task> "Read ~/.claude/herdr-briefs/<task>/brief.md and carry it out."` (no `--wait`).
6. Tell the user what launched where. Don't wait or poll.

Report-back block (paste into every brief):

```
When finished or blocked on a user decision:
1. Write ~/.claude/herdr-briefs/<task>/report.md (under ~60 lines): outcome, files/commits/branch, checks + results, open questions.
2. herdr agent prompt <parent-name> "[child <task>] done: ~/.claude/herdr-briefs/<task>/report.md"  (use "blocked:" if you need an answer; no --wait)
3. Stop. Don't merge, remove the worktree or close your tab.
```

## Report arrives

- Read the report, verify (diff, tests). It's a claim, not proof.
- `blocked:` → `herdr agent prompt <task> "<answer>"`. Leave it running.

## Cleanup (after a `done:` report is verified)

Idle Claude sessions hold memory. Close each finished child right away; only close what this session launched (ids in `~/.claude/herdr-briefs/<task>/ids`).

- Read-only child: `herdr tab close <tab_id>`.
- Code child: first `git -C <worktree> status --porcelain` must be empty and the work committed on its branch (else ask the child to commit, or ask the user). Then `herdr workspace close <workspace_id>`. Branch and checkout stay on disk.
- After merge, with the user's go-ahead: `herdr worktree remove --workspace <id>` and delete the branch.
- Merging always needs the user's go-ahead.
- Before launching new children, `herdr agent list`: close any of yours already reported done.
