#!/usr/bin/env bash
set -euo pipefail
WORKSPACE="/home/kavia/workspace/code-generation/tic-tac-toe-classic-231898-231907/tic_tac_toe_native_app"
WORKSPACE=$(realpath -m "${WORKSPACE}")
cd "${WORKSPACE}"
mkdir -p validation logs
# record runtime versions
python3 -V > validation/python_version.txt 2>&1 || true
python3 -c "import pytest; print(getattr(pytest,'__version__','unknown'))" > validation/pytest_version.txt 2>&1 || true
# run CLI and save output
if ! PYTHONPATH="${WORKSPACE}" python3 app_cli.py > validation/cli_output.json 2>validation/cli_err.log; then
  echo 'ERROR: app_cli failed, see validation/cli_err.log' >&2
  cat validation/cli_err.log >&2 || true
  exit 3
fi
# include pytest results if present
[ -f validation/pytest_output.txt ] && echo 'pytest results available' > validation/pytest_present.txt || true
# GUI validation only if DISPLAY set
if [ -z "${DISPLAY:-}" ]; then
  echo 'DISPLAY not set; skipping GUI validation' > validation/gui_skip.txt
  echo 'validation: ok (headless only)'
  exit 0
fi
# lightweight X accessibility check: try a short Tk probe
if ! PYTHONPATH="${WORKSPACE}" python3 - <<'PY' > validation/x_check.log 2>&1
try:
    from tkinter import Tk
    t=Tk()
    t.update_idletasks()
    t.destroy()
    print('OK')
except Exception as e:
    print('XCHECK-ERROR', e)
    raise
PY
then
  echo 'X server unreachable or permission denied; skipping GUI validation' > validation/gui_skip.txt
  exit 0
fi
# start GUI and preserve start script stderr/stdout to logs
./start_gui.sh > logs/start_gui.out 2> logs/start_gui.err || { cat logs/start_gui.err >&2 || true; echo 'ERROR: start_gui failed' >&2; exit 4; }
PID_FILE=.run/pid
if [ ! -f "${PID_FILE}" ]; then
  echo 'GUI failed to create pid file' >&2; ls -l .run || true; exit 5
fi
GUI_PID=$(cat "${PID_FILE}")
if ! kill -0 "${GUI_PID}" >/dev/null 2>&1; then
  echo 'GUI process not running' >&2; ps -ef > validation/ps_after_gui.txt; exit 6
fi
# stop GUI gracefully
./stop_gui.sh || true
# ensure terminated
if [ -f "${PID_FILE}" ]; then
  PID=$(cat "${PID_FILE}" 2>/dev/null || echo "")
  if [ -n "${PID}" ] && kill -0 "${PID}" >/dev/null 2>&1; then
    kill -9 "${PID}" 2>/dev/null || true
  fi
  rm -f "${PID_FILE}" || true
fi
# provide concise evidence
ls -l validation logs || true
echo 'validation: ok'
