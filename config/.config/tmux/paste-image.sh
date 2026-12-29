#!/bin/sh
# Cmd-v with an image on the clipboard. Ghostty only pastes text, so its cmd+v also sends
# Alt-F12, which tmux binds to this: when there is no text to paste, press Ctrl-v in the pane,
# the key AI CLIs read a clipboard image on. Other programs use Ctrl-v for something else.
# usage: paste-image.sh <pane id> <pane command>
case $2 in
  claude | codex | [0-9]*.[0-9]*.[0-9]*) ;; # Claude Code's process is named after its version
  *) exit 0 ;;
esac
command -v pbpaste >/dev/null || exit 0
[ "$(pbpaste | head -c 1 | wc -c)" -eq 0 ] || exit 0
tmux send-keys -t "$1" C-v
