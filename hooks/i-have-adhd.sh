#!/bin/sh
# SessionStart: inject the i-have-adhd ruleset (minus frontmatter) into every session.
f="$HOME/.claude/skills/i-have-adhd/SKILL.md"
[ -f "$f" ] || exit 0
printf 'ADHD MODE ACTIVE (always-on). The ruleset below applies to every response. "stop adhd mode" turns it off for this session.\n\n'
awk 'NR==1 && /^---/ {fm=1; next} fm && /^---/ {fm=0; next} !fm' "$f"
