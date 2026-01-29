#!/usr/bin/env bash
set -euo pipefail
WORKSPACE="/home/kavia/workspace/code-generation/tic-tac-toe-classic-231898-231907/tic_tac_toe_native_app"
cd "$WORKSPACE"
# Build check: syntax compile
python3 -m py_compile app.py
# Runtime check: import tkinter
python3 - <<'PY'
import sys
try:
    import tkinter
except Exception:
    print('EVIDENCE: tkinter-import-failed', file=sys.stderr); sys.exit(3)
print('EVIDENCE: tkinter-import-ok')
PY
# Run pytest first (tests use isolated PIDFILES)
export WORKSPACE="$WORKSPACE"
python3 -m pytest -q || (echo 'EVIDENCE: tests-failed' >&2; exit 7)
echo 'EVIDENCE: tests-passed'
# Independent lifecycle verification using distinct PIDFILE
PIDFILE="$WORKSPACE/.tictactoe_validation.pid"
LOGFILE="$WORKSPACE/tictactoe_validation.log"
export PIDFILE LOGFILE DISPLAY=${DISPLAY:-:99}
PID_RAW=$(bash "$WORKSPACE/start.sh")
if [ -z "$PID_RAW" ]; then
  echo 'EVIDENCE: start-failed' >&2; exit 4
fi
if ! printf "%s" "$PID_RAW" | grep -qE '^[0-9]+$'; then
  echo 'EVIDENCE: start-returned-non-numeric-pid' >&2; bash "$WORKSPACE/stop.sh" || true; exit 5
fi
PID=$PID_RAW
sleep 0.5
if kill -0 "$PID" >/dev/null 2>&1; then
  echo "EVIDENCE: app-started pid=$PID"
else
  echo "EVIDENCE: app-failed-to-start" >&2; bash "$WORKSPACE/stop.sh" || true; exit 6
fi
# Stop app cleanly
bash "$WORKSPACE/stop.sh"
# Final check and cleanup
rm -f "$PIDFILE" >/dev/null 2>&1 || true
echo 'EVIDENCE: app-stopped'
