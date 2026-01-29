#!/usr/bin/env bash
set -euo pipefail
# build step is minimal for this Python project - syntax check
WORKSPACE="/home/kavia/workspace/code-generation/tic-tac-toe-classic-231898-231907/tic_tac_toe_native_app"
python3 -m py_compile "$WORKSPACE/app.py"
