#!/bin/sh
# Runs tmux-continuum's autosave check once a minute. continuum runs it from the status bar, which
# is hidden here. It decides by itself whether 15 minutes have passed. Started by tmux.conf; a
# reload starts a new one, and the old one then stops, as it does when the tmux server ends.
save=$TMUX_PLUGIN_MANAGER_PATH/tmux-continuum/scripts/continuum_save.sh
tmux set -g @autosave_pid $$
while sleep "${1:-60}" && [ "$(tmux show -gqv @autosave_pid 2>/dev/null)" = $$ ]; do
  "$save" >/dev/null 2>&1
done
exit 0
