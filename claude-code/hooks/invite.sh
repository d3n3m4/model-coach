#!/bin/sh
# Hook UserPromptSubmit : transmet au coach (~/.claude/rules/model-coach.md) le réglage relevé
# par ligne-etat.sh et distingue ouverture de session vs changement manuel de modèle/effort.
# Muet si rien n'a été relevé (claude -p, Remote Control…). Aucun accès réseau.
umask 077
here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
sid=$(jq -r '.session_id // empty' 2>/dev/null)
case "$sid" in ''|*[!A-Za-z0-9_-]*) exit 0 ;; esac

if [ -n "${XDG_RUNTIME_DIR:-}" ] && [ -d "$XDG_RUNTIME_DIR" ] && [ ! -L "$XDG_RUNTIME_DIR" ] && [ -O "$XDG_RUNTIME_DIR" ]; then
  d="${XDG_RUNTIME_DIR%/}/model-coach"
else
  d="$here/.state"
fi
[ -d "$d" ] && [ ! -L "$d" ] && [ -O "$d" ] || exit 0

f="$d/$sid"
vu="$d/$sid.vu"
[ -s "$f" ] && [ ! -L "$f" ] || exit 0

cur=$(jq -c '.' "$f" 2>/dev/null) || exit 0
[ -n "$cur" ] || exit 0

prev=""
if [ -s "$vu" ] && [ ! -L "$vu" ]; then
  prev=$(jq -c '.' "$vu" 2>/dev/null)
fi

printf '%s\n' "$cur" | jq -c '{modele, effort}' > "$vu.tmp" 2>/dev/null && mv -f "$vu.tmp" "$vu"

jq -nc --argjson cur "$cur" --argjson prev "${prev:-null}" '
  def fmt(o): (o.modele // "?") + (if (o.effort // "") != "" then " (" + o.effort + ")" else "" end);
  def pc: (round | tostring) + " %";
  def head:
    if $prev == null then
      "ouverture : " + fmt($cur)
    elif ($prev.modele != $cur.modele) or ($prev.effort != $cur.effort) then
      "changement manuel : " + fmt($prev) + " → " + fmt($cur)
    else
      "actif : " + fmt($cur)
    end;
  def quotas:
    [
      (if ($cur.h5 | type) == "number" then "5 h " + ($cur.h5 | pc) else empty end),
      (if ($cur.j7 | type) == "number" then "7 j " + ($cur.j7 | pc) else empty end)
    ] | if length > 0 then "quota " + join(", ") else empty end;
  def extras:
    [
      (if ($cur.ctx | type) == "number" then "ctx " + ($cur.ctx | pc) else empty end),
      quotas
    ] | if length > 0 then " · " + join(" · ") else "" end;
  {hookSpecificOutput: {
    hookEventName: "UserPromptSubmit",
    additionalContext: ("[model-coach] " + head + extras)
  }}' 2>/dev/null
exit 0
