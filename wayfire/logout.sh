#!/bin/bash

if [ -z "$(pidof wlogout)" ]
then
    $(wlogout)
else
    $(killall wlogout)
fi