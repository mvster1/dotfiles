#!/bin/sh
USER="f9c6d9"
DISPLAY=":0"
XAUTHORITY="/home/$USER/.Xauthority"
case "$3" in close) su - "$USER" -c "DISPLAY=$DISPLAY XAUTHORITY=$XAUTHORITY /usr/bin/slock" &;; esac
