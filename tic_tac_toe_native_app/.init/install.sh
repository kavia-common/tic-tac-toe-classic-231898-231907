#!/usr/bin/env bash
set -euo pipefail
WORKSPACE="/home/kavia/workspace/code-generation/tic-tac-toe-classic-231898-231907/tic_tac_toe_native_app"
# Ensure python3-tk present and create /etc/profile.d entry idempotently
if ! dpkg -s python3-tk >/dev/null 2>&1; then
  sudo DEBIAN_FRONTEND=noninteractive apt-get update -qq && sudo DEBIAN_FRONTEND=noninteractive apt-get install -y -qq python3-tk || (echo "WARN: python3-tk install failed" >&2)
fi
PROFILE=/etc/profile.d/tictactoe_env.sh
if ! grep -q '^\s*export DISPLAY=' /etc/profile.d/*.sh 2>/dev/null || ! grep -q '^\s*export DISPLAY=' "$PROFILE" 2>/dev/null; then
  sudo tee "$PROFILE" >/dev/null <<'SH' || true
# default DISPLAY for tictactoe tests when none is set
if [ -z "${DISPLAY:-}" ]; then
  export DISPLAY=:99
fi
SH
fi
# Ensure pytest available via pip (install only if import fails)
python3 - <<'PY'
import sys
try:
    import pytest
except Exception:
    sys.exit(2)
sys.exit(0)
PY
if [ $? -eq 2 ]; then
  python3 -m pip install --quiet pytest || (echo "ERROR: pip pytest install failed" >&2; exit 1)
fi
