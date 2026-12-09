#!/bin/sh
set -eu

CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
RULES_FILE="$CLAUDE_DIR/rules/model-coach.md"
HOOKS_DIR="$CLAUDE_DIR/hooks/model-coach"
SETTINGS="$CLAUDE_DIR/settings.json"
HOOK_STATUS="$HOOKS_DIR/statusline.sh"
HOOK_PROMPT="$HOOKS_DIR/prompt-hook.sh"
CHAIN_FILE="$HOOKS_DIR/statusline-chain"

prev_status=""
if [ -s "$CHAIN_FILE" ]; then
  prev_status=$(cat "$CHAIN_FILE")
fi

if [ -f "$SETTINGS" ] && command -v jq >/dev/null 2>&1; then
  jq --arg prompt "$HOOK_PROMPT" --arg status "$HOOK_STATUS" --arg prev "$prev_status" '
    (if (.hooks.UserPromptSubmit | type) == "array" then
       .hooks.UserPromptSubmit |= map(select(((.hooks // []) | any(.[]; .command == $prompt)) | not))
       | if (.hooks.UserPromptSubmit | length) == 0 then del(.hooks.UserPromptSubmit) else . end
     else . end)
    | if (.statusLine.command // "") == $status then
        if $prev != "" then .statusLine = {type: "command", command: $prev}
        else del(.statusLine) end
      else . end
  ' "$SETTINGS" > "$SETTINGS.tmp" && mv -f "$SETTINGS.tmp" "$SETTINGS"
fi

rm -f "$RULES_FILE"
rm -rf "$HOOKS_DIR"

printf 'model-coach uninstalled from %s\n' "$CLAUDE_DIR"
if [ -n "$prev_status" ]; then
  printf '  - restored previous statusLine: %s\n' "$prev_status"
fi
