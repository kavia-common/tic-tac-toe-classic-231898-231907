#!/usr/bin/env bash
set -euo pipefail
WORKSPACE="/home/kavia/workspace/code-generation/tic-tac-toe-classic-231898-231907/tic_tac_toe_native_app"
WORKSPACE=$(realpath -m "${WORKSPACE}")
cd "${WORKSPACE}"
./start_gui.sh > logs/start_gui_wrapper.out 2> logs/start_gui_wrapper.err || (cat logs/start_gui_wrapper.err >&2 || true; exit 1)
