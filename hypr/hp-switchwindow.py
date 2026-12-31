#!/usr/bin/python3
import json
import subprocess
import time


def main():
    # 若已有 fuzzel 实例，关闭并退出
    if subprocess.run(["pkill", "-f", "fuzzel"]).returncode == 0:
        return

    raw = subprocess.run(
        ["hyprctl", "clients", "-j"], capture_output=True, text=True
    ).stdout
    clients = json.loads(raw)
    if not clients:
        return

    # 按 focusHistoryID 排序，并交换前两个（快速切换到上一个窗口）
    clients.sort(key=lambda c: c.get("focusHistoryID", 0))
    if len(clients) > 1:
        clients[0], clients[1] = clients[1], clients[0]

    entries = []
    for c in clients:
        ws_name = c.get("workspace", {}).get("name", "")
        ws_display = ws_name[len("special:") :] if ws_name.startswith("special:") else ws_name
        display = f"{ws_display:{3}}{c.get('title', '')}"
        entries.append((c["address"], ws_name, bool(c.get("floating")), display))

    chosen_idx = subprocess.run(
        [
            "fuzzel",
            "--dmenu",
            "--index",
            "--prompt",
            "",
            "--lines",
            "15",
            "--width",
            "120"
        ],
        input="\n".join(e[3] for e in entries) + "\n",
        capture_output=True,
        text=True,
    ).stdout.strip()

    if not chosen_idx:
        return

    idx = int(chosen_idx)
    if not 0 <= idx < len(entries):
        return

    win_addr, ws_name, is_floating, _ = entries[idx]

    # 处理特殊工作区
    if ws_name.startswith("special:"):
        special_name = ws_name[len("special:"):]
        arg = f'"{special_name}"' if special_name else ""
        subprocess.run(
            ["hyprctl", "dispatch", f"hl.dsp.workspace.toggle_special({arg})"]
        )
        time.sleep(0.05)

    subprocess.run(
        ["hyprctl", "dispatch", f"hl.dsp.focus({{ window = 'address:{win_addr}' }})"]
    )

    if is_floating:
        subprocess.run(
            [
                "hyprctl",
                "dispatch",
                f"hl.dsp.window.alter_zorder({{ mode = 'top', window = 'address:{win_addr}' }})",
            ]
        )


if __name__ == "__main__":
    main()
