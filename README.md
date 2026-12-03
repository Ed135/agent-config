# claude-config

My global Claude Code setup (`~/.claude`): CLAUDE.md, settings, status line, hooks, output styles, and skills.

The repo lives directly in `~/.claude`. `.gitignore` is an allowlist, so sessions, history, caches, plugins, and project memory never get committed.

## Set up a new machine

```bash
cd ~/.claude   # run claude once first if it doesn't exist
git init -b main
git remote add origin git@github.com:Ed135/claude-config.git
git fetch origin
git checkout -f main   # overwrites local copies of tracked files
```

## Sync

```bash
cd ~/.claude && git pull          # get changes
cd ~/.claude && git add -A && git commit -m "..." && git push   # share changes
```

## Notes

- Skills `blast-radius`, `interrogate`, `unslop`, `how`, `why`, `swarm`, `correct`, `principle-*` are cherry-picked from [cursor/plugins pstack](https://github.com/cursor/plugins/tree/main/pstack) (MIT). `docs/harness/claude-code.md` is pstack's adapter, which some of them link to.
- `hooks/herdr-agent-state.sh` is installed and managed by herdr; it does nothing unless `HERDR_ENV=1`.
- `statusline.sh` needs `jq` and `bc`.
