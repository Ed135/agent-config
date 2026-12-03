#!/bin/bash
input=$(cat)

MODEL=$(echo "$input" | jq -r '.model.display_name')
IN_TOK=$(echo "$input" | jq -r '.context_window.total_input_tokens // 0')
OUT_TOK=$(echo "$input" | jq -r '.context_window.total_output_tokens // 0')
MAX_TOK=$(echo "$input" | jq -r '.context_window.context_window_size // 200000')
PCT=$(echo "$input" | jq -r '.context_window.used_percentage // 0' | cut -d. -f1)
FIVE_H=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty')
RESETS_AT=$(echo "$input" | jq -r '.rate_limits.five_hour.resets_at // empty')

fmt_tokens() {
  local n=$1
  if [ "$n" -ge 1000 ]; then
    printf '%.1fk' "$(echo "$n / 1000" | bc -l)" | sed 's/\.0k$/k/'
  else
    echo "$n"
  fi
}

USED_TOK=$((IN_TOK + OUT_TOK))
USED_FMT=$(fmt_tokens "$USED_TOK")
MAX_FMT=$(fmt_tokens "$MAX_TOK")

FIVE_H_STR=""
if [ -n "$FIVE_H" ]; then
  FIVE_H_ROUND=$(printf '%.0f' "$FIVE_H")
  FIVE_H_STR=" | 5h: ${FIVE_H_ROUND}%"
  if [ -n "$RESETS_AT" ]; then
    NOW=$(date +%s)
    REMAINING_MIN=$(( (RESETS_AT - NOW) / 60 ))
    if [ "$REMAINING_MIN" -gt 0 ]; then
      FIVE_H_STR="${FIVE_H_STR} (resets in $((REMAINING_MIN / 60))h $((REMAINING_MIN % 60))m)"
    fi
  fi
fi

echo "[$MODEL] 🔢 ${USED_FMT}/${MAX_FMT} tokens (${PCT}%)${FIVE_H_STR}"
