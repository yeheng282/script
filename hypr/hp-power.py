#!/usr/bin/python3
import subprocess

def show_fuzzel() -> str:
    cmd_list = 'l. 锁屏(lock)\ne. 离开(logout)\nu. 睡眠(suspend)\nr. 重启(reboot)\ns. 关机(shutdown)'
    fuzzel_cmd = 'echo -ne "{}" | fuzzel -d -a top-right \
            --x-margin=4 --y-margin=4 -l 5 -w 20 -p "󰐥  "'.format(cmd_list)
    return subprocess.run(fuzzel_cmd, shell=True, capture_output=True, text=True).stdout

def run_cmd(key: str):
    cmd = ''
    match key:
        case 'l':
            cmd = 'loginctl lock-session'
        case 'e':
            cmd = 'loginctl terminate-user $USER'
        case 'u':
            cmd = 'systemctl suspend'
        case 'r':
            cmd = 'systemctl reboot'
        case 's':
            cmd = 'systemctl poweroff'
        case _:
            cmd = ''
    if len(cmd) > 0:
        subprocess.run(cmd, shell=True)
    
def main():
    kill_result = subprocess.run('pkill fuzzel', shell=True).returncode
    if (kill_result == 0):
        exit(0)

    cmd_str = show_fuzzel()
    if len(cmd_str) == 0:
        exit(1)

    key = cmd_str.split('.')[0]
    run_cmd(key)

if __name__ == '__main__':
    main()
