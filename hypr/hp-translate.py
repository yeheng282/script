#!/usr/bin/python3
import subprocess

def show_fuzzel() -> str:
    fuzzel_cmd = 'fuzzel -d -a top --y-margin=4 -l 0 -w 30 -p "󰊿 "'
    return subprocess.run(fuzzel_cmd, shell=True, capture_output=True, text=True).stdout

def translate_word(word: str):
    cmd = 'sdcv -u "简明英汉字典增强版" -n "{}"'.format(word)
    result = subprocess.run(cmd, shell=True, capture_output=True, text=True).stdout
    subprocess.run('notify-send "Translation Result" "{}"'.format(result), shell=True)

def main():
    kill_result = subprocess.run('pkill fuzzel', shell=True).returncode
    if (kill_result == 0):
        exit(0)

    cmd_str = show_fuzzel()
    if len(cmd_str) == 0:
        exit(1)

    # Assuming the first word is the one to translate
    word = cmd_str.split()[0]
    translate_word(word)

if __name__ == '__main__':
    main()
