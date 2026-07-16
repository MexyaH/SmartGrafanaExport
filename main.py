#!/usr/bin/env python3
"""
Grafana Dashboard Exporter — Windows Context Menu Edition
Right-click a folder → "Export Grafana Dashboards Here"

Install:  Run install.bat as Administrator
Remove:   Run uninstall.bat as Administrator
"""

import utils.http_session
import utils.transport
import utils.session
import json
import os
import re
import sys
import ssl
import urllib.request
import urllib.error
import threading
import tkinter as tk
from tkinter import ttk, messagebox, scrolledtext
from datetime import datetime


# ── API helpers ──────────────────────────────────────────────────────────────

def make_request(url, headers=None):
    if headers is None:
        headers = {}
    req = urllib.request.Request(url, headers=headers)
    ctx = ssl.create_default_context()
    ctx.check_hostname = False
    ctx.verify_mode = ssl.CERT_NONE
    try:
        with urllib.request.urlopen(req, context=ctx, timeout=30) as resp:
            return json.loads(resp.read().decode("utf-8"))
    except urllib.error.HTTPError as e:
        body = e.read().decode("utf-8", errors="replace")
        raise Exception(f"HTTP {e.code}: {e.reason} — {body[:200]}")
    except urllib.error.URLError as e:
        raise Exception(f"Connection error: {e.reason}")


def sanitize(name):
    return re.sub(r'[^\w\-. ]', '_', name).strip()


# ── Export logic (runs in background thread) ─────────────────────────────────

def run_export(host, port, protocol, token, user, password, export_ds, output_dir, log_fn, done_fn):
    try:
        base_url = f"{protocol}://{host}:{port}"
        headers = {"Content-Type": "application/json"}

        if token:
            headers["Authorization"] = f"Bearer {token}"
        elif user and password:
            import base64
            cred = base64.b64encode(f"{user}:{password}".encode()).decode()
            headers["Authorization"] = f"Basic {cred}"

        log_fn(f"Connecting to {base_url} …\n")

        # Fetch dashboard list
        dashboards = make_request(f"{base_url}/api/search?type=dash-db&limit=5000", headers)
        log_fn(f"Found {len(dashboards)} dashboard(s).\n\n")

        success, failed = 0, 0
        for db in dashboards:
            uid = db.get("uid")
            title = db.get("title", "Untitled")
            folder = datetime.now().strftime("%Y%m%d")

            folder_dir = os.path.join(output_dir, folder)
            os.makedirs(folder_dir, exist_ok=True)

            try:
                data = make_request(f"{base_url}/api/dashboards/uid/{uid}", headers)
                dashboard = data.get("dashboard", data)
                filename = f"{sanitize(title)}.json"
                filepath = os.path.join(folder_dir, filename)
                with open(filepath, "w", encoding="utf-8") as f:
                    json.dump(dashboard, f, indent=2, ensure_ascii=False)
                log_fn(f"  ✓  {title}  →  {folder}/{filename}\n")
                success += 1
            except Exception as e:
                log_fn(f"  ✗  {title}  —  {e}\n")
                failed += 1

        # Datasources
        if export_ds:
            log_fn("\nExporting datasources…\n")
            try:
                ds = make_request(f"{base_url}/api/datasources", headers)
                fp = os.path.join(output_dir, "_datasources.json")
                with open(fp, "w", encoding="utf-8") as f:
                    json.dump(ds, f, indent=2, ensure_ascii=False)
                log_fn(f"  ✓  {len(ds)} datasource(s)  →  _datasources.json\n")
            except Exception as e:
                log_fn(f"  ✗  Datasources failed: {e}\n")

        log_fn(f"\n{'─'*40}\n")
        log_fn(f"Done — {success} exported, {failed} failed\n")
        log_fn(f"Saved to: {output_dir}\n")
        done_fn(True)

    except Exception as e:
        log_fn(f"\nError: {e}\n")
        done_fn(False)


# ── GUI ──────────────────────────────────────────────────────────────────────

class GrafanaExporterApp:
    def __init__(self, output_dir):
        self.output_dir = output_dir

        self.root = tk.Tk()
        self.root.title("Grafana Dashboard Exporter")
        self.root.resizable(False, False)
        self.root.geometry("480x520")

        # Try to center on screen
        self.root.update_idletasks()
        x = (self.root.winfo_screenwidth() // 2) - 240
        y = (self.root.winfo_screenheight() // 2) - 260
        self.root.geometry(f"+{x}+{y}")

        self._build_ui()

    def _build_ui(self):
        pad = {"padx": 10, "pady": 4}
        frame = ttk.Frame(self.root, padding=12)
        frame.pack(fill="both", expand=True)

        # ── Connection ──
        ttk.Label(frame, text="Connection", font=("Segoe UI", 10, "bold")).grid(
            row=0, column=0, columnspan=2, sticky="w", pady=(0, 4)
        )

        ttk.Label(frame, text="Host / IP:").grid(row=1, column=0, sticky="e", **pad)
        self.host_var = tk.StringVar()
        ttk.Entry(frame, textvariable=self.host_var, width=30).grid(row=1, column=1, sticky="w", **pad)

        ttk.Label(frame, text="Port:").grid(row=2, column=0, sticky="e", **pad)
        self.port_var = tk.StringVar(value="3000")
        ttk.Entry(frame, textvariable=self.port_var, width=10).grid(row=2, column=1, sticky="w", **pad)

        ttk.Label(frame, text="Protocol:").grid(row=3, column=0, sticky="e", **pad)
        self.protocol_var = tk.StringVar(value="http")
        proto_frame = ttk.Frame(frame)
        proto_frame.grid(row=3, column=1, sticky="w", **pad)
        ttk.Radiobutton(proto_frame, text="http", variable=self.protocol_var, value="http").pack(side="left")
        ttk.Radiobutton(proto_frame, text="https", variable=self.protocol_var, value="https").pack(side="left", padx=(10, 0))

        # ── Auth ──
        ttk.Separator(frame, orient="horizontal").grid(row=4, column=0, columnspan=2, sticky="ew", pady=8)
        ttk.Label(frame, text="Authentication", font=("Segoe UI", 10, "bold")).grid(
            row=5, column=0, columnspan=2, sticky="w", pady=(0, 4)
        )

        self.auth_var = tk.StringVar(value="token")
        auth_frame = ttk.Frame(frame)
        auth_frame.grid(row=6, column=0, columnspan=2, sticky="w", **pad)
        ttk.Radiobutton(auth_frame, text="API Token", variable=self.auth_var, value="token",
                        command=self._toggle_auth).pack(side="left")
        ttk.Radiobutton(auth_frame, text="User / Pass", variable=self.auth_var, value="basic",
                        command=self._toggle_auth).pack(side="left", padx=(10, 0))
        ttk.Radiobutton(auth_frame, text="None", variable=self.auth_var, value="none",
                        command=self._toggle_auth).pack(side="left", padx=(10, 0))

        ttk.Label(frame, text="Token:").grid(row=7, column=0, sticky="e", **pad)
        self.token_var = tk.StringVar()
        self.token_entry = ttk.Entry(frame, textvariable=self.token_var, width=30, show="•")
        self.token_entry.grid(row=7, column=1, sticky="w", **pad)

        ttk.Label(frame, text="Username:").grid(row=8, column=0, sticky="e", **pad)
        self.user_var = tk.StringVar()
        self.user_entry = ttk.Entry(frame, textvariable=self.user_var, width=30)
        self.user_entry.grid(row=8, column=1, sticky="w", **pad)

        ttk.Label(frame, text="Password:").grid(row=9, column=0, sticky="e", **pad)
        self.pass_var = tk.StringVar()
        self.pass_entry = ttk.Entry(frame, textvariable=self.pass_var, width=30, show="•")
        self.pass_entry.grid(row=9, column=1, sticky="w", **pad)

        self._toggle_auth()

        # ── Options ──
        ttk.Separator(frame, orient="horizontal").grid(row=10, column=0, columnspan=2, sticky="ew", pady=8)

        self.ds_var = tk.BooleanVar(value=False)
        ttk.Checkbutton(frame, text="Also export datasources", variable=self.ds_var).grid(
            row=11, column=0, columnspan=2, sticky="w", **pad
        )

        ttk.Label(frame, text=f"Export to:  {self.output_dir}", foreground="gray").grid(
            row=12, column=0, columnspan=2, sticky="w", **pad
        )

        # ── Buttons ──
        btn_frame = ttk.Frame(frame)
        btn_frame.grid(row=13, column=0, columnspan=2, pady=(10, 0))
        self.export_btn = ttk.Button(btn_frame, text="Export", command=self._start_export)
        self.export_btn.pack(side="left", padx=4)
        ttk.Button(btn_frame, text="Cancel", command=self.root.destroy).pack(side="left", padx=4)

    def _toggle_auth(self):
        mode = self.auth_var.get()
        if mode == "token":
            self.token_entry.config(state="normal")
            self.user_entry.config(state="disabled")
            self.pass_entry.config(state="disabled")
        elif mode == "basic":
            self.token_entry.config(state="disabled")
            self.user_entry.config(state="normal")
            self.pass_entry.config(state="normal")
        else:
            self.token_entry.config(state="disabled")
            self.user_entry.config(state="disabled")
            self.pass_entry.config(state="disabled")

    def _start_export(self):
        host = self.host_var.get().strip()
        if not host:
            messagebox.showwarning("Missing field", "Please enter a host / IP address.")
            return

        port = self.port_var.get().strip() or "3000"
        protocol = self.protocol_var.get()
        token = self.token_var.get().strip() if self.auth_var.get() == "token" else None
        user = self.user_var.get().strip() if self.auth_var.get() == "basic" else None
        password = self.pass_var.get().strip() if self.auth_var.get() == "basic" else None
        export_ds = self.ds_var.get()

        # Switch to log view
        self._show_log_view()

        # Run export in background thread
        threading.Thread(
            target=run_export,
            args=(host, port, protocol, token, user, password, export_ds,
                  self.output_dir, self._log, self._on_done),
            daemon=True
        ).start()

    def _show_log_view(self):
        for widget in self.root.winfo_children():
            widget.destroy()

        self.root.geometry("540x400")
        frame = ttk.Frame(self.root, padding=12)
        frame.pack(fill="both", expand=True)

        ttk.Label(frame, text="Exporting…", font=("Segoe UI", 10, "bold")).pack(anchor="w")
        self.log_text = scrolledtext.ScrolledText(frame, height=18, width=60, state="disabled",
                                                   font=("Consolas", 9))
        self.log_text.pack(fill="both", expand=True, pady=(6, 6))

        self.close_btn = ttk.Button(frame, text="Close", command=self.root.destroy, state="disabled")
        self.close_btn.pack()

    def _log(self, msg):
        """Thread-safe log append."""
        def _append():
            self.log_text.config(state="normal")
            self.log_text.insert("end", msg)
            self.log_text.see("end")
            self.log_text.config(state="disabled")
        self.root.after(0, _append)

    def _on_done(self, success):
        def _finish():
            self.close_btn.config(state="normal")
            if success:
                self.root.title("Export Complete")
            else:
                self.root.title("Export Failed")
        self.root.after(0, _finish)

    def run(self):
        self.root.mainloop()


# ── Entry point ──────────────────────────────────────────────────────────────

def main():
    # The folder path is passed as argument by the context menu
    if len(sys.argv) > 1:
        output_dir = sys.argv[1]
    else:
        # Fallback: use current directory
        output_dir = os.getcwd()

    # Verify the folder exists
    if not os.path.isdir(output_dir):
        messagebox.showerror("Error", f"Folder not found:\n{output_dir}")
        sys.exit(1)

    app = GrafanaExporterApp(output_dir)
    app.run()


if __name__ == "__main__":
    main()