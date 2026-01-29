#!/usr/bin/env bash
set -euo pipefail
WORKSPACE="/home/kavia/workspace/code-generation/tic-tac-toe-classic-231898-231907/tic_tac_toe_native_app"
mkdir -p "$WORKSPACE"
# app.py - minimal tkinter app that keeps running until terminated
cat > "$WORKSPACE/app.py" <<'PY'
import os
import sys
import tkinter as tk
import signal

def main():
    root = tk.Tk()
    root.title('TicTacToe Minimal')
    # make window small and withdraw so it doesn't require interaction
    root.geometry('1x1+0+0')
    try:
        root.withdraw()
    except Exception:
        pass
    def handle(signum, frame):
        try:
            root.quit()
        except Exception:
            pass
        sys.exit(0)
    signal.signal(signal.SIGTERM, handle)
    signal.signal(signal.SIGINT, handle)
    # run mainloop
    root.mainloop()

if __name__ == '__main__':
    main()
PY
# start.sh - daemonize app, write PID atomically
cat > "$WORKSPACE/start.sh" <<'SH'
#!/usr/bin/env bash
set -euo pipefail
WORKSPACE="/home/kavia/workspace/code-generation/tic-tac-toe-classic-231898-231907/tic_tac_toe_native_app"
PIDFILE="${PIDFILE:-$WORKSPACE/.tictactoe.pid}"
LOGFILE="${LOGFILE:-$WORKSPACE/tictactoe.log}"
export DISPLAY="${DISPLAY:-:99}"
mkdir -p "$(dirname "$PIDFILE")" || true
# Start in background using setsid so it detaches
setsid python3 "$WORKSPACE/app.py" >>"$LOGFILE" 2>&1 &
PID=$!
# write atomically
tmp="${PIDFILE}.tmp"
printf "%s" "$PID" > "$tmp" && mv "$tmp" "$PIDFILE"
printf "%s" "$PID"
SH
chmod +x "$WORKSPACE/start.sh"
# stop.sh - graceful stop then force
cat > "$WORKSPACE/stop.sh" <<'SH'
#!/usr/bin/env bash
set -euo pipefail
WORKSPACE="/home/kavia/workspace/code-generation/tic-tac-toe-classic-231898-231907/tic_tac_toe_native_app"
PIDFILE="${PIDFILE:-$WORKSPACE/.tictactoe.pid}"
if [ ! -f "$PIDFILE" ]; then
  exit 0
fi
PID=$(cat "$PIDFILE" 2>/dev/null || true)
if [ -z "$PID" ]; then
  rm -f "$PIDFILE" || true
  exit 0
fi
# send TERM and wait
if kill -0 "$PID" >/dev/null 2>&1; then
  kill "$PID" || true
  # wait up to 5s
  for i in {1..10}; do
    if kill -0 "$PID" >/dev/null 2>&1; then
      sleep 0.5
    else
      break
    fi
  done
  if kill -0 "$PID" >/dev/null 2>&1; then
    kill -9 "$PID" || true
  fi
fi
rm -f "$PIDFILE" || true
SH
chmod +x "$WORKSPACE/stop.sh"
# requirements.txt
cat > "$WORKSPACE/requirements.txt" <<'REQ'
pytest
REQ
# pytest tests
mkdir -p "$WORKSPACE/tests"
cat > "$WORKSPACE/tests/test_tkinter_import.py" <<'PY'
import pytest

@pytest.mark.skipif(True, reason='placeholder')
def test_placeholder():
    assert True
PY
# A functional test that starts and stops the app using isolated PIDFILE
cat > "$WORKSPACE/tests/test_lifecycle.py" <<'PY'
import os
import subprocess
import time
import sys
import pathlib

WORKSPACE = os.environ.get('WORKSPACE', os.path.abspath(os.path.join(os.path.dirname(__file__), '..')))

def test_start_stop(tmp_path):
    pidfile = str(tmp_path / 'test_tictactoe.pid')
    logfile = str(tmp_path / 'test_tictactoe.log')
    env = os.environ.copy()
    env['PIDFILE'] = pidfile
    env['LOGFILE'] = logfile
    env['WORKSPACE'] = WORKSPACE
    env.setdefault('DISPLAY', ':99')
    # start
    p = subprocess.run([str(pathlib.Path(WORKSPACE)/'start.sh')], env=env, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
    assert p.returncode == 0
    pid = p.stdout.strip()
    assert pid.isdigit()
    # wait for process
    time.sleep(0.5)
    try:
        os.kill(int(pid), 0)
    except Exception as e:
        pytest.fail(f'Process not running: {e}')
    # stop
    stop = subprocess.run([str(pathlib.Path(WORKSPACE)/'stop.sh')], env=env, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
    # allow cleanup
    time.sleep(0.2)
    # ensure pidfile gone or process dead
    with pytest.raises(Exception):
        os.kill(int(pid), 0)
PY
