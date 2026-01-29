#!/usr/bin/env bash
set -euo pipefail
WORKSPACE="/home/kavia/workspace/code-generation/tic-tac-toe-classic-231898-231907/tic_tac_toe_native_app"
WORKSPACE=$(realpath -m "${WORKSPACE}")
cd "${WORKSPACE}"
mkdir -p logs validation
# ensure pytest installed (idempotent)
if ! python3 -c "import pytest" >/dev/null 2>&1; then
  python3 -m pip install --user pytest >"${WORKSPACE}/logs/pip_install.log" 2>&1 || python3 -m pip install pytest >"${WORKSPACE}/logs/pip_install.log" 2>&1 || true
fi
# run pytest with explicit PYTHONPATH
PYTHONPATH="${WORKSPACE}" pytest -q --maxfail=1 tests | tee validation/pytest_output.txt
