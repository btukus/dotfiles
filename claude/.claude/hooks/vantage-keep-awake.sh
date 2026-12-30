#!/bin/sh
# Keep the Mac awake while Claude Code is working, through Vantage Keep Awake.
#   UserPromptSubmit -> hold   (until Claude finishes, or its process exits)
#   Stop             -> release
# The hold only prevents system sleep: the screen still dims and locks.
# Silent no-op when the `vantage` command is not installed.

cat >/dev/null 2>&1   # the hook's JSON on stdin is not needed

action="$1"
cli="${VANTAGE_CLI:-$HOME/.local/bin/vantage}"
[ -x "$cli" ] || exit 0

# Find the `claude` process this hook belongs to (usually our parent).
pid=$PPID
i=0
while [ "$i" -lt 6 ] && [ -n "$pid" ] && [ "$pid" -gt 1 ]; do
    case "$(ps -o comm= -p "$pid" 2>/dev/null)" in
        *claude*) break ;;
    esac
    pid=$(ps -o ppid= -p "$pid" 2>/dev/null | tr -d ' ')
    i=$((i + 1))
done
case "$(ps -o comm= -p "$pid" 2>/dev/null)" in
    *claude*) ;;
    *) exit 0 ;;
esac

id="claude-$pid"
case "$action" in
    hold)    "$cli" keep-awake hold --id "$id" --while-pid "$pid" >/dev/null 2>&1 ;;
    release) "$cli" keep-awake release --id "$id" >/dev/null 2>&1 ;;
esac
exit 0
