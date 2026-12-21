#!/bin/sh
set -eu

if ! command -v jq >/dev/null 2>&1; then
  printf 'Error: jq is required (e.g. brew install jq / sudo apt install jq / sudo pacman -S jq).\n' >&2
  exit 1
fi

SRC=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
RULES_DIR="$CLAUDE_DIR/rules"
HOOKS_DIR="$CLAUDE_DIR/hooks/model-coach"
SETTINGS="$CLAUDE_DIR/settings.json"
HOOK_STATUS="$HOOKS_DIR/statusline.sh"
HOOK_PROMPT="$HOOKS_DIR/prompt-hook.sh"
CHAIN_FILE="$HOOKS_DIR/statusline-chain"

mkdir -p "$RULES_DIR" "$HOOKS_DIR"

cp "$SRC/rules/model-coach.md" "$RULES_DIR/model-coach.md"
cp "$SRC/hooks/statusline.sh" "$HOOK_STATUS"
cp "$SRC/hooks/prompt-hook.sh" "$HOOK_PROMPT"
chmod 755 "$HOOK_STATUS" "$HOOK_PROMPT"

if [ ! -f "$SETTINGS" ]; then
  printf '{}\n' > "$SETTINGS"
else
  if ! jq empty "$SETTINGS" >/dev/null 2>&1; then
    printf 'Error: %s is not valid JSON.\n' "$SETTINGS" >&2
    exit 1
  fi
  if [ ! -f "$SETTINGS.bak-before-model-coach" ]; then
    cp "$SETTINGS" "$SETTINGS.bak-before-model-coach"
  fi
fi

# Preserve any pre-existing statusLine command by chaining it via statusline-chain
existing_status=$(jq -r 'if (.statusLine.type == "command") then (.statusLine.command // "") else "" end' "$SETTINGS")
case "$existing_status" in
  ''|"$HOOK_STATUS"|*model-coach/statusline.sh*|*model-coach/ligne-etat.sh*) ;;
  *) printf '%s\n' "$existing_status" > "$CHAIN_FILE" ;;
esac

jq --arg prompt "$HOOK_PROMPT" --arg status "$HOOK_STATUS" '
  .hooks = (.hooks // {})
  | .hooks.UserPromptSubmit = (
      (.hooks.UserPromptSubmit // [])
      | map(select(((.hooks // []) | any(.[]; (.command // "") | endswith("/hooks/model-coach/invite.sh"))) | not))
      | if any(.[]; (.hooks // []) | any(.[]; .command == $prompt)) then .
        else . + [{matcher: "", hooks: [{type: "command", command: $prompt}]}]
        end
    )
  | .statusLine = {type: "command", command: $status}
' "$SETTINGS" > "$SETTINGS.tmp" && mv -f "$SETTINGS.tmp" "$SETTINGS"

printf 'model-coach installed in %s\n' "$CLAUDE_DIR"
printf '  - rule  : %s\n' "$RULES_DIR/model-coach.md"
printf '  - hooks : %s\n' "$HOOKS_DIR"
if [ -s "$CHAIN_FILE" ]; then
  printf '  - bar   : chained to %s\n' "$(cat "$CHAIN_FILE")"
else
  printf '  - bar   : built-in (model · effort · ctx · 5h · 7d)\n'
fi
printf 'Restart Claude Code to activate.\n'
