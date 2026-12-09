#!/bin/sh
# Ligne d'état Claude Code (statusLine) : relève localement modèle, effort, contexte et quota
# de la session pour invite.sh (aucun appel réseau), puis délègue à l'ancienne statusLine si
# présente dans statusline-chain, sinon affiche une barre minimale autonome.
umask 077
in=$(cat)
here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

if [ -n "${XDG_RUNTIME_DIR:-}" ] && [ -d "$XDG_RUNTIME_DIR" ] && [ ! -L "$XDG_RUNTIME_DIR" ] && [ -O "$XDG_RUNTIME_DIR" ]; then
  d="${XDG_RUNTIME_DIR%/}/model-coach"
else
  d="$here/.state"
fi

sid=$(printf '%s' "$in" | jq -r '.session_id // empty' 2>/dev/null)
case "$sid" in
  ''|*[!A-Za-z0-9_-]*) ;;
  *) mkdir -p "$d" 2>/dev/null && chmod 700 "$d" 2>/dev/null
     if [ -d "$d" ] && [ ! -L "$d" ] && [ -O "$d" ]; then
       printf '%s' "$in" | jq -c '{
           modele: ((.model.display_name // .model.id // "?") | sub(" \\(1M context\\)$"; "")),
           effort: (.effort.level // null),
           ctx: (.context_window.used_percentage // null),
           h5: (.rate_limits.five_hour.used_percentage // null),
           j7: (.rate_limits.seven_day.used_percentage // null)}' > "$d/$sid.tmp" 2>/dev/null &&
       mv -f "$d/$sid.tmp" "$d/$sid"
     fi ;;
esac

# Chaînage optionnel de la statusLine préexistante (enregistrée à l'installation)
if [ -s "$here/statusline-chain" ]; then
  chain=$(cat "$here/statusline-chain")
  printf '%s' "$in" | sh -c "$chain"
  exit $?
fi

printf '%s' "$in" | jq -r '
  def pc: if type == "number" then (round | tostring) + "%" else empty end;
  [((.model.display_name // .model.id // "?") | sub(" \\(1M context\\)$"; ""))
    + (if (.effort.level // "") != "" then " (" + .effort.level + ")" else "" end),
   (if (.context_window.used_percentage | type) == "number" then "ctx " + (.context_window.used_percentage | pc) else empty end),
   (if (.rate_limits.five_hour.used_percentage | type) == "number" then "5h " + (.rate_limits.five_hour.used_percentage | pc) else empty end),
   (if (.rate_limits.seven_day.used_percentage | type) == "number" then "7j " + (.rate_limits.seven_day.used_percentage | pc) else empty end)]
  | join(" · ")' 2>/dev/null
