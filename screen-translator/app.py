import argparse
import json
import queue
import threading
import tkinter as tk
import traceback
from pathlib import Path
from tkinter import messagebox, simpledialog

import keyboard

from core import Region, capture_region, detect_language, recognize_text, translate_text

CONFIG_PATH = Path.home() / ".screen-translator" / "config.json"
DEFAULT_CONFIG = {
    "target_language": "ru",
    "hotkey": "ctrl+shift+t",
    "quit_hotkey": "ctrl+shift+q",
    "tesseract_lang": "eng+rus",
}


def load_config() -> dict:
    if CONFIG_PATH.exists():
        saved = json.loads(CONFIG_PATH.read_text(encoding="utf-8"))
        return {**DEFAULT_CONFIG, **saved}
    return dict(DEFAULT_CONFIG)


def save_config(config: dict) -> None:
    CONFIG_PATH.parent.mkdir(parents=True, exist_ok=True)
    CONFIG_PATH.write_text(json.dumps(config, ensure_ascii=False, indent=2), encoding="utf-8")


class SelectionWindow(tk.Toplevel):
    def __init__(self, root: tk.Tk, on_done, on_cancel):
        super().__init__(root)
        self.overrideredirect(True)
        self.attributes("-topmost", True)
        self.attributes("-transparentcolor", "magenta")
        self.config(bg="magenta", cursor="crosshair")
        width = root.winfo_screenwidth()
        height = root.winfo_screenheight()
        self.geometry(f"{width}x{height}+0+0")
        self.start = None
        self.rect = None
        self.on_done = on_done
        self.on_cancel = on_cancel
        self.bind("<ButtonPress-1>", self.on_press)
        self.bind("<B1-Motion>", self.on_drag)
        self.bind("<ButtonRelease-1>", self.on_release)
        self.bind("<Escape>", lambda _event: self.cancel())

    def on_press(self, event):
        self.start = (event.x, event.y)
        self.rect = self.create_rectangle(event.x, event.y, event.x, event.y, outline="lime", width=2)

    def on_drag(self, event):
        if self.start and self.rect:
            self.coords(self.rect, self.start[0], self.start[1], event.x, event.y)

    def on_release(self, event):
        if not self.start:
            return
        x1, y1 = self.start
        x2, y2 = event.x, event.y
        self.destroy()
        width, height = abs(x2 - x1), abs(y2 - y1)
        if width < 10 or height < 10:
            self.on_cancel()
            return
        region = Region(left=min(x1, x2), top=min(y1, y2), width=width, height=height)
        self.on_done(region)

    def cancel(self):
        self.destroy()
        self.on_cancel()


class TranslatorApp:
    def __init__(self, config: dict):
        self.config = config
        self.root = tk.Tk()
        self.root.title("Переводчик с экрана")
        self.root.resizable(False, False)
        self.root.protocol("WM_DELETE_WINDOW", self.root.destroy)
        tk.Label(self.root, text="Программа работает", font=("Segoe UI", 12, "bold")).pack(padx=20, pady=(16, 4))
        tk.Label(
            self.root,
            text=f"{self.config['hotkey']} — перевести область\n{self.config['quit_hotkey']} — выход",
            justify="center",
        ).pack(padx=20, pady=4)
        tk.Button(self.root, text="Выход", command=self.root.destroy).pack(pady=(4, 16))
        self.events = queue.Queue()
        self.busy = False

    def ask_settings(self, first_run: bool) -> None:
        title = "Первый запуск" if first_run else "Настройки"
        target = simpledialog.askstring(
            title,
            "На какой язык переводить? (код языка: ru, en, de, fr, es, uk ...)",
            initialvalue=self.config["target_language"],
        )
        if target:
            self.config["target_language"] = target.strip()
        hotkey = simpledialog.askstring(
            title,
            "Горячая клавиша для перевода области (например, ctrl+shift+t)",
            initialvalue=self.config["hotkey"],
        )
        if hotkey:
            self.config["hotkey"] = hotkey.strip()

    def run(self) -> None:
        keyboard.on_key_press(self.config["hotkey"], lambda _event: self.events.put("select"))
        keyboard.on_key_press(self.config["quit_hotkey"], lambda _event: self.root.destroy())
        self.root.after(100, self.poll_events)
        try:
            self.root.mainloop()
        finally:
            keyboard.unhook_all()

    def poll_events(self) -> None:
        try:
            while True:
                self.handle(self.events.get_nowait())
        except queue.Empty:
            pass
        self.root.after(100, self.poll_events)

    def handle(self, event) -> None:
        kind = event[0]
        if kind == "select":
            if not self.busy:
                self.busy = True
                SelectionWindow(
                    self.root,
                    on_done=self.on_region,
                    on_cancel=self.on_selection_cancelled,
                )
        elif kind == "message":
            self.busy = False
            messagebox.showwarning("Переводчик с экрана", event[1])
        elif kind == "result":
            self.busy = False
            self.show_result(*event[1:])

    def on_selection_cancelled(self) -> None:
        self.busy = False

    def on_region(self, region: Region) -> None:
        threading.Thread(target=self.process, args=(region,), daemon=True).start()

    def process(self, region: Region) -> None:
        try:
            image = capture_region(region)
            text = recognize_text(image, self.config["tesseract_lang"])
            if not text:
                self.events.put(("message", "Текст не распознан. Проверьте языки Tesseract в настройках."))
                return
            translated, source = translate_text(text, detect_language(text), self.config["target_language"])
            self.events.put(("result", region, text, translated, source))
        except Exception as exc:
            self.events.put(("message", f"Ошибка: {exc}"))

    def show_result(self, region: Region, original: str, translated: str, source: str) -> None:
        self.root.clipboard_clear()
        self.root.clipboard_append(translated)
        win = tk.Toplevel(self.root)
        win.attributes("-topmost", True)
        win.title(f"Перевод: {source} -> {self.config['target_language']}")
        x = region.left
        y = region.top + region.height + 10
        win.geometry(f"440x340+{x}+{y}")
        tk.Label(win, text="Оригинал:").pack(anchor="w", padx=8, pady=(8, 0))
        original_text = tk.Text(win, height=6, wrap="word")
        original_text.pack(fill="both", expand=True, padx=8)
        original_text.insert("1.0", original)
        tk.Label(win, text="Перевод (уже в буфере обмена):").pack(anchor="w", padx=8, pady=(4, 0))
        translated_text = tk.Text(win, height=8, wrap="word")
        translated_text.pack(fill="both", expand=True, padx=8)
        translated_text.insert("1.0", translated)
        tk.Label(win, text="Esc — закрыть").pack(pady=4)
        win.bind("<Escape>", lambda _event: win.destroy())


def show_fatal_error(exc: Exception) -> None:
    traceback.print_exc()
    error_log = CONFIG_PATH.parent / "error.log"
    try:
        CONFIG_PATH.parent.mkdir(parents=True, exist_ok=True)
        error_log.write_text(traceback.format_exc(), encoding="utf-8")
    except Exception:
        pass
    try:
        root = tk.Tk()
        root.withdraw()
        messagebox.showerror(
            "Переводчик с экрана",
            f"Не удалось запустить программу:\n{exc}\n\nПодробности сохранены в {error_log}",
        )
        root.destroy()
    except Exception:
        pass


def main() -> None:
    parser = argparse.ArgumentParser(description="Переводчик с экрана по хоткею (Windows)")
    parser.add_argument("--target", help="Целевой язык, например ru, en, de")
    parser.add_argument("--hotkey", help="Горячая клавиша, например ctrl+shift+t")
    parser.add_argument("--reset-config", action="store_true", help="Сбросить сохранённые настройки")
    args = parser.parse_args()

    if args.reset_config and CONFIG_PATH.exists():
        CONFIG_PATH.unlink()

    first_run = not CONFIG_PATH.exists()
    config = load_config()
    if args.target:
        config["target_language"] = args.target
    if args.hotkey:
        config["hotkey"] = args.hotkey

    app = TranslatorApp(config)
    if first_run or args.target or args.hotkey:
        app.ask_settings(first_run)
    save_config(config)
    app.run()


if __name__ == "__main__":
    try:
        main()
    except Exception as exc:
        show_fatal_error(exc)
