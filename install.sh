#!/bin/sh
set -eu

if ! command -v jq >/dev/null 2>&1; then
  printf 'Erreur : jq est requis (ex. brew install jq / sudo apt install jq / sudo pacman -S jq).\n' >&2
  exit 1
fi

SRC=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
RULES_DIR="$CLAUDE_DIR/rules"
HOOKS_DIR="$CLAUDE_DIR/hooks/model-coach"
SETTINGS="$CLAUDE_DIR/settings.json"
HOOK_STATUS="$HOOKS_DIR/ligne-etat.sh"
HOOK_INVITE="$HOOKS_DIR/invite.sh"
CHAIN_FILE="$HOOKS_DIR/statusline-chain"

mkdir -p "$RULES_DIR" "$HOOKS_DIR"

cp "$SRC/rules/model-coach.md" "$RULES_DIR/model-coach.md"
cp "$SRC/hooks/ligne-etat.sh" "$HOOK_STATUS"
cp "$SRC/hooks/invite.sh" "$HOOK_INVITE"
chmod 755 "$HOOK_STATUS" "$HOOK_INVITE"

if [ ! -f "$SETTINGS" ]; then
  printf '{}\n' > "$SETTINGS"
else
  if ! jq empty "$SETTINGS" >/dev/null 2>&1; then
    printf 'Erreur : %s ne contient pas un JSON valide.\n' "$SETTINGS" >&2
    exit 1
  fi
  if [ ! -f "$SETTINGS.bak-avant-model-coach" ]; then
    cp "$SETTINGS" "$SETTINGS.bak-avant-model-coach"
  fi
fi

# Préserve une éventuelle statusLine existante en la chaînant via statusline-chain
existing_status=$(jq -r 'if (.statusLine.type == "command") then (.statusLine.command // "") else "" end' "$SETTINGS")
if [ -n "$existing_status" ] && [ "$existing_status" != "$HOOK_STATUS" ]; then
  printf '%s\n' "$existing_status" > "$CHAIN_FILE"
fi

jq --arg invite "$HOOK_INVITE" --arg status "$HOOK_STATUS" '
  .hooks = (.hooks // {})
  | .hooks.UserPromptSubmit = (
      (.hooks.UserPromptSubmit // [])
      | if any(.[]; (.hooks // []) | any(.[]; .command == $invite)) then .
        else . + [{matcher: "", hooks: [{type: "command", command: $invite}]}]
        end
    )
  | .statusLine = {type: "command", command: $status}
' "$SETTINGS" > "$SETTINGS.tmp" && mv -f "$SETTINGS.tmp" "$SETTINGS"

printf 'model-coach installé dans %s\n' "$CLAUDE_DIR"
printf '  - règle  : %s\n' "$RULES_DIR/model-coach.md"
printf '  - hooks  : %s\n' "$HOOKS_DIR"
if [ -s "$CHAIN_FILE" ]; then
  printf '  - barre  : chaînée vers %s\n' "$(cat "$CHAIN_FILE")"
else
  printf '  - barre  : autonome (modèle · effort · ctx · 5h · 7j)\n'
fi
printf 'Relance Claude Code pour activer le coach.\n'
