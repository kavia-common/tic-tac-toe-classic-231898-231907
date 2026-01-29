#!/usr/bin/env bash
set -euo pipefail
WORKSPACE="/home/kavia/workspace/code-generation/tic-tac-toe-classic-231898-231907/tic_tac_toe_native_app"
mkdir -p "${WORKSPACE}" "${WORKSPACE}/src" "${WORKSPACE}/tests"
cd "${WORKSPACE}"
cat > src/__init__.py <<'PY'
# src package for tic tac toe
PY
cat > src/game.py <<'PY'
# Minimal Tic-Tac-Toe logic, console interface
class Board:
    def __init__(self):
        self.cells = [' ']*9
    def mark(self, idx, symbol):
        if 0<=idx<9 and self.cells[idx]==' ':
            self.cells[idx]=symbol; return True
        return False
    def winner(self):
        lines=[(0,1,2),(3,4,5),(6,7,8),(0,3,6),(1,4,7),(2,5,8),(0,4,8),(2,4,6)]
        for a,b,c in lines:
            if self.cells[a]==self.cells[b]==self.cells[c] and self.cells[a] != ' ':
                return self.cells[a]
        return None
    def __str__(self):
        rows=[self.cells[i:i+3] for i in range(0,9,3)]
        return '\n'.join(['|'.join(r) for r in rows])

def play_demo():
    b=Board()
    b.mark(0,'X'); b.mark(4,'O'); b.mark(1,'X'); b.mark(8,'O'); b.mark(2,'X')
    print(str(b))
    print('Winner:', b.winner())

if __name__=='__main__':
    play_demo()
PY
cat > src/gui.py <<'PY'
# Optional GUI demo. Defensive: print friendly message and exit cleanly if tkinter is not available.
try:
    import tkinter as tk
except Exception:
    print('tkinter not available; install python3-tk to run the GUI (e.g. apt install -y python3-tk)')
    # Exit non-zero to signal GUI couldn't start, but avoid tracebacks that confuse users
    raise SystemExit(2)

from src.game import Board

def launch_gui():
    root = tk.Tk()
    root.title('TicTacToe - Demo')
    label = tk.Label(root, text='TicTacToe Demo - window will remain open')
    label.pack()
    root.mainloop()

if __name__ == '__main__':
    launch_gui()
PY
cat > Makefile <<'MK'
.PHONY: run gui test
run:
	python3 -m src.game

gui:
	python3 -m src.gui || echo "GUI failed: tkinter may be missing"

test:
	python3 -m pytest -q --maxfail=1
MK
cat > start.sh <<'SH'
#!/usr/bin/env bash
set -euo pipefail
WORKSPACE="/home/kavia/workspace/code-generation/tic-tac-toe-classic-231898-231907/tic_tac_toe_native_app"
# ensure persisted vars available in this non-login shell
# if the profile script is absent, source will be skipped silently
source /etc/profile.d/tic_tac_toe_env.sh || true
cd "${WORKSPACE}"
python3 -m src.game
SH
chmod +x start.sh
cat > requirements.txt <<'RQ'
pytest>=7.0,<8
RQ
cat > tests/test_game.py <<'PYT'
from src.game import Board

def test_mark_and_winner():
    b=Board()
    assert b.mark(0,'X')
    assert b.mark(1,'X')
    assert b.mark(2,'X')
    assert b.winner()=='X'
PYT
# Create workspace-local .app_data and persist PYTHONPATH file
mkdir -p .app_data
cat > .app_data/APP_DATA <<'AD'
# Placeholder app data dir for tic tac toe
AD
# Create /etc/profile.d script to persist PATH and PYTHONPATH (idempotent, runtime-safe)
# Use sudo as this is a global location; writing the same content is idempotent
sudo bash -c 'cat > /etc/profile.d/tic_tac_toe_env.sh <<"ENV"
# tic_tac_toe environment exports - do not expand \$HOME here
# Prepend python3's bin dir to PATH once and ensure \$HOME/.local/bin is on PATH at runtime
PY_BIN_DIR="$(dirname "$(command -v python3 || echo /usr/bin/python3)")"
if ! echo "\$PATH" | /bin/grep -q "\$PY_BIN_DIR"; then
    export PATH="\$PY_BIN_DIR:\$PATH"
fi
# ensure user-local bin is available for non-login shells
export PATH="\$HOME/.local/bin:\$PATH"
# set PYTHONPATH to include workspace src at runtime
export PYTHONPATH="${WORKSPACE}/src:\${PYTHONPATH:-}"
ENV'

# Ensure correct permissions
sudo chmod 644 /etc/profile.d/tic_tac_toe_env.sh

# Final note: printing created files summary
ls -l src tests Makefile start.sh requirements.txt .app_data /etc/profile.d/tic_tac_toe_env.sh >/dev/null 2>&1 || true
