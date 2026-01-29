import tkinter as tk
class TicTacToeApp(tk.Tk):
    def __init__(self):
        super().__init__()
        self.title('Tic-Tac-Toe - Dev')
        self.geometry('300x320')
        self.resizable(False, False)
        self._build()
    def _build(self):
        frame = tk.Frame(self)
        frame.pack(expand=True)
        for r in range(3):
            for c in range(3):
                b = tk.Button(frame, text=' ', width=8, height=4)
                b.grid(row=r, column=c, padx=2, pady=2)
if __name__ == '__main__':
    app = TicTacToeApp()
    app.mainloop()
