#!/bin/bash

if [ -z "$(pidof wofi)" ]
then
    $(wofi -S drun -I -W 400 -H 650 -l 1 -x 1 -y 1)
else
    $(killall wofi)
fi
