#!/bin/bash

set_background() {
    if [ -n "$(pidof swaybg)" ]; then
        killall swaybg
    fi

    pic=$(find ~/Pictures/wallpapers/ -type f | head -n $1 | tail -n 1)
    swaybg -i ${pic} -m fill &
}

count=$(find ~/Pictures/wallpapers/ -type f | wc -l)
index=$(($RANDOM % ($count - 1) + 1))
while true; do
    if [ $index -gt $count ]
    then
        index=1
    fi
    set_background $index
    index=$(($index + 1))
    sleep 15m
done



