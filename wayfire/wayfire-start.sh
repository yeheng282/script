#!/bin/bash
if [ -z $DISPLAY ] && [ "$(tty)" = "/dev/tty1" ]; then
        $(systemd-run --user --slice=session --wait --unit=wayfire wayfire)
fi