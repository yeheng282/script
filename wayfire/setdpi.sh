#!/bin/bash
if [ -z "$1" ]; then
        echo "no find parameter!"
        exit -1
fi

if [ ! -e ~/.Xresources ]; then
        touch ~/.Xresources
fi

src_dpi=$(cat ~/.Xresources | grep -E "^Xft.dpi")
dest_dpi="Xft.dpi: $1"
if [ "${src_dpi}" != "${dest_dpi}" ]; then
	if [ -z "${src_dpi}" ]; then
		echo ${dest_dpi} >> ~/.Xresources
	else
		sed -i "s/${src_dpi}/${dest_dpi}/g" ~/.Xresources
	fi
fi

xrdb -merge ~/.Xresources
xrandr --dpi $1
