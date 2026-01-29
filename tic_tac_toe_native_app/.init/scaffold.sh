#!/usr/bin/env bash
set -euo pipefail
WORKSPACE="/home/kavia/workspace/code-generation/tic-tac-toe-classic-231898-231907/tic_tac_toe_native_app"
WORKSPACE=$(realpath -m "${WORKSPACE}")
cd "${WORKSPACE}"
mkdir -p src/tictactoe .run tests logs validation
# minimal package
cat > src/tictactoe/__init__.py <<'PY'
from .game import Board
__all__ = ['Board']
PY
cat > src/tictactoe/game.py <<'PY'
import json
class Board:
    def __init__(self):
        self.cells = [None]*9
    def play(self, pos, mark):
        if pos<0 or pos>8: raise ValueError('pos')
        if self.cells[pos] is not None: raise ValueError('occupied')
        self.cells[pos]=mark
    def state(self):
        return {'cells':self.cells}

if __name__=='__main__':
    b=Board(); print(json.dumps(b.state()))
PY
# CLI entrypoint
cat > app_cli.py <<'PY'
#!/usr/bin/env python3
from tictactoe.game import Board
import json, os
b=Board()
# sample moves
b.play(0,'X')
b.play(4,'O')
print(json.dumps({'result':b.state()}))
PY
chmod +x app_cli.py
# simple GUI starter that runs a Tk window for a short time
cat > app_gui.py <<'PY'
#!/usr/bin/env python3
import tkinter as tk
import time, sys
root = tk.Tk()
root.title('TicTacToe Demo')
label = tk.Label(root, text='TicTacToe GUI')
label.pack()
# keep window open until killed
root.mainloop()
PY
chmod +x app_gui.py
# start and stop scripts
cat > start_gui.sh <<'SH'
#!/usr/bin/env bash
set -euo pipefail
WORKSPACE="${WORKSPACE}"
cd "${WORKSPACE}"
mkdir -p logs .run
PYTHONPATH="${WORKSPACE}" nohup python3 app_gui.py >logs/gui_stdout.log 2>logs/gui_stderr.log &
PID=$!
# wait briefly for process to be alive
sleep 0.5
if ! kill -0 "$PID" >/dev/null 2>&1; then
  cat logs/gui_stderr.log >&2 || true
  echo "GUI died immediately" >&2
  exit 1
fi
echo "$PID" >.run/pid
exit 0
SH
chmod +x start_gui.sh
cat > stop_gui.sh <<'SH'
#!/usr/bin/env bash
set -euo pipefail
WORKSPACE="${WORKSPACE}"
cd "${WORKSPACE}"
PIDFILE=.run/pid
if [ ! -f "$PIDFILE" ]; then
  exit 0
fi
PID=$(cat "$PIDFILE" 2>/dev/null || true)
if [ -n "$PID" ] && kill -0 "$PID" >/dev/null 2>&1; then
  kill "$PID" || true
  sleep 0.3
  if kill -0 "$PID" >/dev/null 2>&1; then
    kill -9 "$PID" >/dev/null 2>&1 || true
  fi
fi
rm -f "$PIDFILE" || true
exit 0
SH
chmod +x stop_gui.sh
# pytest test
cat > tests/test_game.py <<'PY'
from tictactoe.game import Board

def test_play():
    b=Board()
    b.play(0,'X')
    assert b.state()['cells'][0]=='X'
PY
