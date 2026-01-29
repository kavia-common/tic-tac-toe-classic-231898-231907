#!/usr/bin/env bash
set -euo pipefail
WORKSPACE="/home/kavia/workspace/code-generation/tic-tac-toe-classic-231898-231907/tic_tac_toe_native_app"
WORKSPACE=$(realpath -m "${WORKSPACE}")
mkdir -p "${WORKSPACE}/logs"
# ensure python3 present (preinstalled per image) and write /etc/profile.d to persist workspace
sudo bash -c "cat >/etc/profile.d/tic_tac_toe.sh <<'EOF'
export TIC_TAC_TOE_WORKSPACE='${WORKSPACE}'
export TIC_TAC_TOE_ENTRY='app_cli.py'
EOF
" >"${WORKSPACE}/logs/install_profile.log" 2>&1 || true
# check tkinter availability, install python3-tk only if import fails
if ! python3 - <<'PY' 2>/dev/null
try:
    import tkinter
    print('TK-OK')
except Exception:
    raise
PY
; then
  sudo apt-get update -q && sudo DEBIAN_FRONTEND=noninteractive apt-get install -yq python3-tk >"${WORKSPACE}/logs/apt_install.log" 2>&1 || true
fi
