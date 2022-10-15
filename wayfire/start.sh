#!/bin/bash
if [ -z $DISPLAY ] && [ "$(tty)" = "/dev/tty1" ]; then
        # export $(systemctl --user show-environment)
        # exec wayfire
        systemd-run --user --wait --unit wayfire-wm wayfire
fi