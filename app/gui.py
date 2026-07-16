"""Tkinter GUI for the dating-app database.

Adapted from the coursework's Tinder Database Manager: same two-tab layout
(CRUD on the report table + a set of analytical queries), but the data access
now goes through `db.py` (local PostgreSQL, env-configured) instead of hard-coded
cloud credentials.

    python app/gui.py
"""

from __future__ import annotations

import tkinter as tk
from tkinter import scrolledtext, ttk

import db


class DatingAppGUI:
    def __init__(self, root):
        self.root = root
        root.title("Dating-App Database Manager")
        root.geometry("650x520")

        menubar = tk.Menu(root)
        filemenu = tk.Menu(menubar, tearoff=0)
        filemenu.add_command(label="Exit", command=root.quit)
        menubar.add_cascade(label="File", menu=filemenu)
        root.config(menu=menubar)

        self.tabs = ttk.Notebook(root)
        self.crud_tab = ttk.Frame(self.tabs)
        self.query_tab = ttk.Frame(self.tabs)
        self.tabs.add(self.crud_tab, text="CRUD Operations")
        self.tabs.add(self.query_tab, text="Analytical Queries")
        self.tabs.pack(expand=1, fill="both")

        self._build_crud_tab()
        self._build_query_tab()

    # ---------- CRUD tab ----------
    def _build_crud_tab(self):
        tk.Label(self.crud_tab, text="CRUD on Report Table",
                 font=("", 11, "bold")).pack(pady=8)

        create = tk.Frame(self.crud_tab)
        create.pack(pady=4)
        self.entries = {}
        for i, (label, key) in enumerate(
            [("Reporter ID", "reporter"), ("Reported ID", "reported"),
             ("Reason", "reason"), ("Datetime (YYYY-MM-DD HH:MM:SS)", "datetime")]
        ):
            tk.Label(create, text=label + ":").grid(row=i, column=0, sticky="e")
            e = tk.Entry(create, width=32)
            e.grid(row=i, column=1, padx=4, pady=1)
            self.entries[key] = e
        tk.Button(create, text="Create", command=self.do_create).grid(row=4, column=1, sticky="e", pady=3)

        tk.Button(self.crud_tab, text="Read Reports", command=self.do_read).pack(pady=3)

        upd = tk.Frame(self.crud_tab)
        upd.pack(pady=4)
        tk.Label(upd, text="Report ID:").grid(row=0, column=0, sticky="e")
        self.update_id = tk.Entry(upd, width=12)
        self.update_id.grid(row=0, column=1, sticky="w")
        tk.Label(upd, text="New Reason:").grid(row=1, column=0, sticky="e")
        self.new_reason = tk.Entry(upd, width=32)
        self.new_reason.grid(row=1, column=1, padx=4)
        tk.Button(upd, text="Update", command=self.do_update).grid(row=2, column=1, sticky="e", pady=2)

        dele = tk.Frame(self.crud_tab)
        dele.pack(pady=4)
        tk.Label(dele, text="Report ID:").grid(row=0, column=0, sticky="e")
        self.delete_id = tk.Entry(dele, width=12)
        self.delete_id.grid(row=0, column=1, sticky="w")
        tk.Button(dele, text="Delete", command=self.do_delete).grid(row=1, column=1, sticky="e", pady=2)

        self.result_text = scrolledtext.ScrolledText(self.crud_tab, height=9, width=76)
        self.result_text.pack(pady=8)

    # ---------- Query tab ----------
    def _build_query_tab(self):
        tk.Label(self.query_tab, text="Analytical Queries",
                 font=("", 11, "bold")).pack(pady=8)
        for label, sql in db.COMPLEX_QUERIES.items():
            tk.Button(self.query_tab, text=label,
                      command=lambda s=sql: self._show_query(s)).pack(pady=2, fill="x", padx=20)
        self.query_result = scrolledtext.ScrolledText(self.query_tab, height=14, width=76)
        self.query_result.pack(pady=8)

    # ---------- helpers ----------
    @staticmethod
    def _to_int(value):
        return int(value) if value.strip().isdigit() else None

    def do_create(self):
        msg = db.create_report(
            self._to_int(self.entries["reporter"].get()),
            self._to_int(self.entries["reported"].get()),
            self.entries["reason"].get(),
            self.entries["datetime"].get(),
        )
        self.result_text.insert(tk.END, msg + "\n")

    def do_read(self):
        self.result_text.insert(tk.END, db.read_reports() + "\n")

    def do_update(self):
        msg = db.update_report(self._to_int(self.update_id.get()), self.new_reason.get())
        self.result_text.insert(tk.END, msg + "\n")

    def do_delete(self):
        msg = db.delete_report(self._to_int(self.delete_id.get()))
        self.result_text.insert(tk.END, msg + "\n")

    def _show_query(self, sql):
        self.query_result.insert(tk.END, db.run_complex_query(sql) + "\n\n")


if __name__ == "__main__":
    root = tk.Tk()
    app = DatingAppGUI(root)
    root.mainloop()
