#!/usr/bin/env bash
set -euo pipefail

WORKSPACE="/home/kavia/workspace/code-generation/tic-tac-toe-classic-231898-231907/tic_tac_toe_native_app"
cd "${WORKSPACE}"
# Source persisted profile if present (non-fatal)
source /etc/profile.d/tic_tac_toe_env.sh || true
# Ensure current session has user-local bin on PATH so console entrypoints are usable immediately
export PATH="$HOME/.local/bin:${PATH:-}"
# Install pytest using --user to avoid touching system site-packages
if [ -f requirements.txt ]; then
  python3 -m pip install --user -r requirements.txt
else
  python3 -m pip install --user pytest>=7.0,<8
fi
# Validate pytest import
python3 - <<'PY'
import importlib,sys
try:
    importlib.import_module('pytest')
except Exception as e:
    sys.exit('pytest import failed: %s' % e)
print('pytest ok')
PY
# Run the targeted test to verify discovery; fail fast if it fails
python3 -m pytest -q --maxfail=1 -k "test_mark_and_winner"
