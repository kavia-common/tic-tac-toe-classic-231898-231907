#!/usr/bin/env bash
set -euo pipefail
WORKSPACE="/home/kavia/workspace/code-generation/tic-tac-toe-classic-231898-231907/tic_tac_toe_native_app"
cd "$WORKSPACE"
export WORKSPACE="$WORKSPACE"
# Install requirements quietly
python3 -m pip install --quiet -r requirements.txt || true
# Run pytest with quiet output (tests created in scaffold)
python3 -m pytest -q
