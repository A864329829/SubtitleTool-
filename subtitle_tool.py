import tkinter as tk
from tkinter import font as tkfont
import ctypes
from ctypes import wintypes
import json
import os

user32 = ctypes.windll.user32

class SubtitleOverlay:
    def __init__(self, text, size, x, y):
        self.root = tk.Tk()
        self.root.overrideredirect(True)
        self.root.attributes('-topmost', True)
        self.root.configure(bg='#141414')
        self.root.geometry(f'+{x}+{y}')

        self.dragging = False
        self.drag_x = 0
        self.drag_y = 0

        self.label = tk.Label(
            self.root,
            text=text,
            font=('Microsoft YaHei', size),
            fg='white',
            bg='#141414',
            padx=10,
            pady=5
        )
        self.label.pack()

        self.root.bind('<Button-1>', self.start_drag)
        self.root.bind('<B1-Motion>', self.do_drag)
        self.root.bind('<ButtonRelease-1>', self.stop_drag)
        self.root.bind('<Button-3>', lambda e: self.root.destroy())

        self.label.bind('<Button-1>', self.start_drag)
        self.label.bind('<B1-Motion>', self.do_drag)
        self.label.bind('<ButtonRelease-1>', self.stop_drag)
        self.label.bind('<Button-3>', lambda e: self.root.destroy())

        self.root.mainloop()

    def start_drag(self, event):
        self.dragging = True
        self.drag_x = event.x_root - self.root.winfo_x()
        self.drag_y = event.y_root - self.root.winfo_y()

    def do_drag(self, event):
        if self.dragging:
            x = event.x_root - self.drag_x
            y = event.y_root - self.drag_y
            self.root.geometry(f'+{x}+{y}')

    def stop_drag(self, event):
        self.dragging = False


class ConfigApp:
    def __init__(self):
        self.config_file = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'subtitle_config.json')
        self.data = self.load_config()

        self.root = tk.Tk()
        self.root.title('桌面字幕工具 V0.1')
        self.root.geometry('420x380')
        self.root.resizable(False, False)
        self.root.configure(bg='#1a1a2e')

        self.build_ui()
        self.root.mainloop()

    def load_config(self):
        defaults = {'text': '桌面字幕 - 拖动移动，右键关闭', 'size': 32, 'x': 200, 'y': 150}
        if os.path.exists(self.config_file):
            try:
                with open(self.config_file, 'r', encoding='utf-8') as f:
                    saved = json.load(f)
                    defaults.update(saved)
            except Exception:
                pass
        return defaults

    def save_config(self):
        self.data['text'] = self.text_var.get()
        self.data['size'] = int(self.size_var.get())
        self.data['x'] = int(self.x_var.get())
        self.data['y'] = int(self.y_var.get())
        with open(self.config_file, 'w', encoding='utf-8') as f:
            json.dump(self.data, f, ensure_ascii=False, indent=2)

    def build_ui(self):
        title = tk.Label(self.root, text='桌面字幕工具', font=('Microsoft YaHei', 16, 'bold'),
                         fg='#e94560', bg='#1a1a2e')
        title.pack(pady=(15, 10))

        frame = tk.Frame(self.root, bg='#1a1a2e')
        frame.pack(padx=20, fill='x')

        tk.Label(frame, text='字幕文字', font=('Microsoft YaHei', 10),
                 fg='#aaaaaa', bg='#1a1a2e').pack(anchor='w')
        self.text_var = tk.StringVar(value=self.data['text'])
        entry_text = tk.Entry(frame, textvariable=self.text_var, font=('Microsoft YaHei', 12),
                              bg='#16213e', fg='white', insertbackground='white',
                              relief='flat', bd=5)
        entry_text.pack(fill='x', pady=(0, 10))

        row = tk.Frame(frame, bg='#1a1a2e')
        row.pack(fill='x')

        for label_text, var_name, default in [
            ('字体大小', 'size_var', self.data['size']),
            ('X 坐标', 'x_var', self.data['x']),
            ('Y 坐标', 'y_var', self.data['y'])
        ]:
            col = tk.Frame(row, bg='#1a1a2e')
            col.pack(side='left', expand=True, fill='x', padx=(0, 5))
            tk.Label(col, text=label_text, font=('Microsoft YaHei', 10),
                     fg='#aaaaaa', bg='#1a1a2e').pack(anchor='w')
            var = tk.StringVar(value=str(default))
            setattr(self, var_name, var)
            tk.Entry(col, textvariable=var, font=('Microsoft YaHei', 12),
                     bg='#16213e', fg='white', insertbackground='white',
                     relief='flat', bd=5, width=8).pack(fill='x')

        preview_frame = tk.Frame(self.root, bg='#0f0f23', relief='groove', bd=1)
        preview_frame.pack(padx=20, pady=10, fill='x')
        self.preview_label = tk.Label(preview_frame, text=self.data['text'],
                                       font=('Microsoft YaHei', 18), fg='white', bg='#0f0f23',
                                       pady=10)
        self.preview_label.pack()

        self.text_var.trace_add('write', self.update_preview)
        self.size_var.trace_add('write', self.update_preview)

        btn_frame = tk.Frame(self.root, bg='#1a1a2e')
        btn_frame.pack(pady=10)

        btn_show = tk.Button(btn_frame, text='显示到屏幕', font=('Microsoft YaHei', 11, 'bold'),
                             bg='#e94560', fg='white', activebackground='#c73650',
                             relief='flat', padx=20, pady=6, command=self.show_subtitle)
        btn_show.pack(side='left', padx=(0, 8))

        btn_close = tk.Button(btn_frame, text='关闭字幕', font=('Microsoft YaHei', 11),
                              bg='#555555', fg='white', activebackground='#777777',
                              relief='flat', padx=20, pady=6, command=self.close_subtitle)
        btn_close.pack(side='left')

        ver = tk.Label(self.root, text='V0.1', font=('Microsoft YaHei', 8), fg='#555555', bg='#1a1a2e')
        ver.place(relx=1.0, rely=1.0, anchor='se', x=-10, y=-5)

    def update_preview(self, *args):
        try:
            sz = int(self.size_var.get())
        except ValueError:
            sz = 18
        self.preview_label.config(text=self.text_var.get(), font=('Microsoft YaHei', sz))

    def show_subtitle(self):
        self.save_config()
        text = self.text_var.get()
        size = int(self.size_var.get())
        x = int(self.x_var.get())
        y = int(self.y_var.get())
        SubtitleOverlay(text, size, x, y)

    def close_subtitle(self):
        import subprocess
        subprocess.run(['taskkill', '/f', '/im', 'SubtitleTool.exe'], capture_output=True)
        subprocess.run(['taskkill', '/f', '/fi', 'WINDOWTITLE eq Subtitle*'], capture_output=True)


if __name__ == '__main__':
    ConfigApp()
