#!/usr/bin/env bash
set -euo pipefail
WORKSPACE="/home/kavia/workspace/code-generation/tic-tac-toe-classic-231898-231907/tic_tac_toe_native_app"
# Ensure env vars available (safe if file missing)
source /etc/profile.d/tic_tac_toe_env.sh || true
cd "${WORKSPACE}"
# Run tests first (fail fast)
python3 -m pytest -q --maxfail=1
# Run the start wrapper and capture output (console demo)
OUT=$(./start.sh 2>&1) || true
echo "---APP OUTPUT START---"
echo "$OUT" | head -n 50
echo "---APP OUTPUT END---"
# Validate expected content
if ! echo "$OUT" | grep -q "Winner:"; then
  echo "Validation failed: Winner line not found" >&2; exit 5
fi
# Optional GUI validation (commented): requires python3-tk. Example to background and kill cleanly:
# python3 -m src.gui &
# GUI_PID=$!
# sleep 2
# if ps -p ${GUI_PID} >/dev/null 2>&1; then kill ${GUI_PID}; wait ${GUI_PID} || true; fi
