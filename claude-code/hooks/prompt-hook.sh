#!/bin/sh
# UserPromptSubmit hook: injects the setting recorded by statusline.sh into Claude's context
# (~/.claude/rules/model-coach.md) and distinguishes session start vs manual model/effort switch.
# Silent when no state has been recorded (claude -p, headless runs, etc.). Zero network calls.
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
seen="$d/$sid.seen"
[ -s "$f" ] && [ ! -L "$f" ] || exit 0

cur=$(jq -c '.' "$f" 2>/dev/null) || exit 0
[ -n "$cur" ] || exit 0

prev=""
if [ -s "$seen" ] && [ ! -L "$seen" ]; then
  prev=$(jq -c '.' "$seen" 2>/dev/null)
fi

printf '%s\n' "$cur" | jq -c '{model, effort}' > "$seen.tmp" 2>/dev/null && mv -f "$seen.tmp" "$seen"

jq -nc --argjson cur "$cur" --argjson prev "${prev:-null}" '
  def fmt(o): (o.model // "?") + (if (o.effort // "") != "" then " (" + o.effort + ")" else "" end);
  def pc: (round | tostring) + "%";
  def head:
    if $prev == null then
      "session start : " + fmt($cur)
    elif ($prev.model != $cur.model) or ($prev.effort != $cur.effort) then
      "manual change : " + fmt($prev) + " → " + fmt($cur)
    else
      "active : " + fmt($cur)
    end;
  def quotas:
    [
      (if ($cur.h5 | type) == "number" then "5h " + ($cur.h5 | pc) else empty end),
      (if ($cur.d7 | type) == "number" then "7d " + ($cur.d7 | pc) else empty end)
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
