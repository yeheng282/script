#!/bin/bash

if [ -z "$(pidof wlogout)" ]
then
    $(wlogout -b 6)
else
    $(killall wlogout)
fi