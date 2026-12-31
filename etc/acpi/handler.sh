#!/bin/sh
# vim: set ts=4 sw=4:
#
# This is the default ACPI handler script that is configured in
# /etc/acpi/events/anything to be called for every ACPI event.
# You can edit it and add your own actions; treat it as a configuration file.
#
# lid-closed, power-supply-ac and suspend are scripts located in
# /usr/share/acpid/.
#
PATH="/usr/share/acpid:$PATH"
alias log='logger -t acpid'

# Lock the X session, then suspend. The lock must be up before the machine
# sleeps, or the open windows show on wake.
lock_and_suspend() {
	# an open menu or screenshot holds the keyboard, and slock cannot lock then
	pkill -x rofi; pkill -x flameshot; sleep 0.2
	pidof slock >/dev/null || su f9c6d9 -c 'DISPLAY=:0 XAUTHORITY=/home/f9c6d9/.Xauthority exec /usr/bin/slock' &
	sleep 1 # give slock time to cover the screen
	suspend
}

# <dev-class>:<dev-name>:<notif-value>:<sup-value>
case "$1:$2:$3:$4" in

button/power:PWRF:* | button/power:PBTN:*)
	log 'Power button pressed'
	# If we have a lid (notebook), suspend to RAM, otherwise power off.
	for f in /proc/acpi/button/lid/LID*; do break; done
	if [ -e "$f" ]; then
		lock_and_suspend
	else
		poweroff
	fi
;;
button/sleep:SLPB:*)
	log 'Sleep button pressed'
	lock_and_suspend
;;
button/lid:*:close:*)
	log 'Lid closed'
	# Suspend to RAM, plugged in or not.
	lock_and_suspend
;;
ac_adapter:*:*:*0)
	log 'AC adapter unplugged'
	# Suspend to RAM if notebook's lid is closed.
	lid-closed && lock_and_suspend
;;
esac

exit 0
