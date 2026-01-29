#!/usr/bin/env bash
set -euo pipefail
# testing - run pytest to verify tests pass (safe PYTHONPATH handling)
WORKSPACE="/home/kavia/workspace/code-generation/tic-tac-toe-classic-231898-231907/tic_tac_toe_native_app"
# Source persisted profile if available (do not fail if missing)
source /etc/profile.d/tic_tac_toe_env.sh || true
cd "${WORKSPACE}"
# Safe PYTHONPATH: avoid unbound variable errors under set -u
export PYTHONPATH="${WORKSPACE}${PYTHONPATH:+:}${PYTHONPATH:-}"
# Ensure user-local bin is in PATH for the session
export PATH="$HOME/.local/bin:${PATH:-}"
# Run pytest via module invocation; fail fast on first test failure
python3 -m pytest -q --maxfail=1
