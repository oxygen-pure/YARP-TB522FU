#!/system/bin/sh
# Called by TWRP when entering fastboot page (process_fastbootd_mode).
start vendor.boot-qti 2>/dev/null
start vendor.health-default 2>/dev/null
setprop sys.usb.configfs 1
# Delay so any prior "none" action finishes, then force fastboot composition
sleep 1
setprop sys.usb.config none
sleep 1
setprop sys.usb.configfs 1
setprop sys.usb.config fastboot
