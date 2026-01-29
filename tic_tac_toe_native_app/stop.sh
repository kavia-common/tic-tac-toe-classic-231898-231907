#!/usr/bin/env bash
set -euo pipefail
PIDFILE=${PIDFILE:-"$WORKSPACE/.tictactoe.pid"}
[ -f "$PIDFILE" ] || exit 0
PID=$(cat "$PIDFILE" 2>/dev/null || true)
if ! printf "%s" "$PID" | grep -qE '^[0-9]+$'; then
  rm -f "$PIDFILE" || true
  exit 0
fi
if kill -0 "$PID" >/dev/null 2>&1; then
  kill -TERM "$PID" >/dev/null 2>&1 || true
  for i in 1 2 3 4 5; do
    sleep 0.2
    if ! kill -0 "$PID" >/dev/null 2>&1; then
      break
    fi
  done
  if kill -0 "$PID" >/dev/null 2>&1; then
    kill -KILL "$PID" >/dev/null 2>&1 || true
  fi
fi
rm -f "$PIDFILE"
