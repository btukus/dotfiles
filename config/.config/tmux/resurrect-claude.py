#!/usr/bin/env python3
"""tmux-resurrect post-save-layout hook: save each Claude Code pane with the chat it has open.

resurrect saves the command as typed ("claude"), which would restore as a new chat. This rewrites
it to `claude --resume <session id>`, so every tab comes back to its own conversation. The id
comes from ~/.claude/sessions/<pid>.json, which Claude Code keeps for each running process. That
file is internal to Claude Code: when it is missing or changes shape, the pane is saved as
`claude --resume`, which opens the chat picker.

usage: resurrect-claude.py <resurrect save file>
"""
import json
import os
import re
import subprocess
import sys
from pathlib import Path

SESSIONS = Path(os.environ.get("CLAUDE_CONFIG_DIR", Path.home() / ".claude")) / "sessions"
# Columns of a "pane" line in the save file
SESSION, WINDOW, PANE, COMMAND = 1, 2, 5, 10


def run(*args):
    return subprocess.run(args, capture_output=True, text=True, check=True).stdout.splitlines()


def chat_ids():
    """{(session, window index, pane index): chat id} for panes whose shell runs claude."""
    parents = dict(line.split() for line in run("ps", "-axo", "pid=,ppid="))
    by_shell = {}
    for file in SESSIONS.glob("*.json"):
        try:
            chat = json.loads(file.read_text())["sessionId"]
        except (OSError, ValueError, KeyError, TypeError):
            continue
        if file.stem in parents and re.fullmatch(r"[0-9a-f-]{36}", str(chat)):
            by_shell[parents[file.stem]] = chat
    fields = "#{session_name}\t#{window_index}\t#{pane_index}\t#{pane_pid}"
    panes = (line.split("\t") for line in run("tmux", "list-panes", "-a", "-F", fields))
    return {(s, w, p): by_shell[pid] for s, w, p, pid in panes if pid in by_shell}


def main():
    save = Path(sys.argv[1])
    ids = chat_ids()
    lines = save.read_text().split("\n")
    for i, line in enumerate(lines):
        col = line.split("\t")
        if col[0] == "pane" and len(col) > COMMAND and re.match(r":claude( |$)", col[COMMAND]):
            chat = ids.get((col[SESSION], col[WINDOW], col[PANE]), "")
            col[COMMAND] = f":claude --resume {chat}".rstrip()
            lines[i] = "\t".join(col)
    save.write_text("\n".join(lines))


main()
