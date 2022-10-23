#!/bin/bash

if [ -z "$(pidof wofi)" ]
then
    $(systemd-run --user --scope --slice=app.slice wofi -S drun -I -n -f -b)
else
    $(killall wofi)
fi
