#!/bin/bash
pkill fuzzel || fuzzel -a top-left -w 30 --x-margin=4 --y-margin=4 -p '󰀻  ' "$*"
