#!/bin/bash
if [ -z "$*" ]; then
    exec uwsm app -- alacritty
else
    exec uwsm app -- alacritty -e "$*"
fi
