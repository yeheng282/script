#!/bin/bash
list="cmyk (C% M% Y% K%)\nhex (#RRGGBB)\nrgb (RGB)\nhsl (H S% L%)\nhsv (H S% %V)"
format=`pkill fuzzel || echo -e $list | fuzzel -d -l 5 -w 30 -p '󰃉  ' | awk -F' ' '{ print $1 }'`
if [ -n "$format" ]; then
    sleep .5
    hyprpicker -af $format
    hyprctl notify 1 5000 "rgb(40a02b)" "配色已复制"
fi
