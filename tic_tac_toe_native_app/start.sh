#!/usr/bin/env bash
set -euo pipefail
WORKSPACE="${WORKSPACE}"
export DISPLAY=${DISPLAY:-:99}
PIDFILE=${PIDFILE:-"$WORKSPACE/.tictactoe.pid"}
LOGFILE=${LOGFILE:-"$WORKSPACE/tictactoe.log"}
TMPPID="$PIDFILE.tmp"
mkdir -p "$(dirname "$PIDFILE")"
setsid python3 "$WORKSPACE/app.py" >>"$LOGFILE" 2>&1 &
PID=$!
printf "%s" "$PID" > "$TMPPID"
mv "$TMPPID" "$PIDFILE"
echo "$PID"
