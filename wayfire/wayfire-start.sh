#!/bin/bash
if [ -z $DISPLAY ] && [ "$(tty)" = "/dev/tty1" ]; then
        export $(systemctl --user show-environment)
        exec wayfire
fi