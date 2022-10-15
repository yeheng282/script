#!/bin/bash
pic=$(find ~/Pictures/wallpapers/lock/ -type f | shuf -n 1)
swaylock -f -e -l -i ${pic}