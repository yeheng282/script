#!/bin/bash
state=$(bluetoothctl show | grep Powered | awk -F: '{print $2}')
state=$(echo $state)
if [ "$state" = "no" ]; then
    bluetoothctl power on
else
    bluetoothctl power off
fi
