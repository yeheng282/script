#!/bin/bash

if [ -z "$(pidof wofi)" ]
then
    $(wofi -S drun -I -n -b)
else
    $(killall wofi)
fi
