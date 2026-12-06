#!/system/bin/sh
# TB522FU: bind configfs gadget only AFTER fastbootd wrote FunctionFS descriptors.
# Binding with only ep0 present causes: udc a600000.dwc3: failed to start g1: -22

LOG=/external_sd/twrp_fastboot_usb.log
[ -d /external_sd ] || LOG=/tmp/twrp_fastboot_usb.log

log() { echo "$(date +%H:%M:%S) $*" >> "$LOG"; }

CTRL="$(getprop sys.usb.controller)"
[ -z "$CTRL" ] && CTRL="$(getprop ro.boot.usbcontroller)"
[ -z "$CTRL" ] && CTRL="a600000.dwc3"

G=/config/usb_gadget/g1
SSUSB_MODE=/sys/bus/platform/devices/a600000.ssusb/mode
ROLE1=/sys/class/usb_role/a600000.ssusb-role-switch/role
ROLE2=/sys/class/usb_role/a600000.dwc3-role-switch/role
PID="$(getprop ro.recovery.usb.fastboot.pid)"
[ -z "$PID" ] && PID=4EE0

force_peripheral() {
    [ -e "$SSUSB_MODE" ] && echo peripheral > "$SSUSB_MODE" 2>/dev/null
    [ -e "$ROLE1" ] && echo device > "$ROLE1" 2>/dev/null
    [ -e "$ROLE2" ] && echo device > "$ROLE2" 2>/dev/null
}

cleanup_funcs() {
    # Only clear UDC if something is bound
    cur="$(cat "$G/UDC" 2>/dev/null)"
    if [ -n "$cur" ] && [ "$cur" != "none" ]; then
        echo none > "$G/UDC" 2>/dev/null
        usleep 100000 2>/dev/null || sleep 0.1
    fi
    rm -f "$G/configs/b.1/f1" "$G/configs/b.1/f2" "$G/configs/b.1/f3" \
          "$G/configs/b.1/f4" "$G/configs/b.1/f5" 2>/dev/null
}

ffs_ready() {
    # ep1/ep2 appear only after fastbootd writes descriptors to ep0
    [ -e /dev/usb-ffs/fastboot/ep1 ] && [ -e /dev/usb-ffs/fastboot/ep2 ] && return 0
    [ "$(getprop sys.usb.ffs.ready)" = "1" ] && [ -e /dev/usb-ffs/fastboot/ep1 ] && return 0
    return 1
}

fastboot_bound() {
    [ "$(cat "$G/UDC" 2>/dev/null)" = "$CTRL" ] || return 1
    case "$(readlink "$G/configs/b.1/f1" 2>/dev/null)" in
        */functions/ffs.fastboot) return 0 ;;
    esac
    return 1
}

bind_once() {
    force_peripheral
    if fastboot_bound; then
        log "already bound udc=$CTRL"
        setprop sys.usb.state fastboot
        return 0
    fi
    cleanup_funcs
    mkdir -p "$G/functions/ffs.fastboot" 2>/dev/null
    if ! grep -q " /dev/usb-ffs/fastboot " /proc/mounts 2>/dev/null; then
        mkdir -p /dev/usb-ffs/fastboot
        mount -t functionfs fastboot /dev/usb-ffs/fastboot \
            -o rmode=0770,fmode=0660,uid=1000,gid=1000,no_disconnect=1 2>/dev/null
    fi
    echo 0x18D1 > "$G/idVendor" 2>/dev/null
    echo "0x${PID}" > "$G/idProduct" 2>/dev/null
    echo 0 > "$G/bDeviceClass" 2>/dev/null
    echo 0 > "$G/bDeviceSubClass" 2>/dev/null
    echo 0 > "$G/bDeviceProtocol" 2>/dev/null
    echo fastboot > "$G/configs/b.1/strings/0x409/configuration" 2>/dev/null
    ln -s "$G/functions/ffs.fastboot" "$G/configs/b.1/f1" 2>/dev/null
    if [ ! -L "$G/configs/b.1/f1" ]; then
        log "ERROR: f1 symlink missing"
        return 1
    fi
    force_peripheral
    echo "$CTRL" > "$G/UDC" 2>/dev/null
    udc="$(cat "$G/UDC" 2>/dev/null)"
    log "bind result udc=[$udc] f1=$(readlink $G/configs/b.1/f1 2>/dev/null) pid=$(cat $G/idProduct 2>/dev/null)"
    if [ -n "$udc" ] && [ "$udc" != "none" ]; then
        setprop sys.usb.state fastboot
        return 0
    fi
    return 1
}

: > "$LOG"
log "start cfg=$(getprop sys.usb.config) ffs=$(getprop sys.usb.ffs.ready) svc=$(getprop init.svc.fastbootd) boot_hal=$(getprop init.svc.vendor.boot-qti)"

# Ensure boot HAL is up (fastbootd needs IBootControl)
if [ "$(getprop init.svc.vendor.boot-qti)" != "running" ]; then
    start vendor.boot-qti 2>/dev/null
    sleep 0.3
fi

force_peripheral

if [ "$(getprop init.svc.fastbootd)" != "running" ]; then
    start fastbootd 2>/dev/null
fi

i=0
while [ "$i" -lt 100 ]; do
    [ "$(getprop sys.usb.config)" = "fastboot" ] || { log "abort cfg=$(getprop sys.usb.config)"; exit 0; }
    svc="$(getprop init.svc.fastbootd)"
    ready="$(getprop sys.usb.ffs.ready)"
    log "wait i=$i ready=$ready svc=$svc ep1=$([ -e /dev/usb-ffs/fastboot/ep1 ] && echo y || echo n) ep2=$([ -e /dev/usb-ffs/fastboot/ep2 ] && echo y || echo n)"
    if ffs_ready; then
        if bind_once; then
            # Hold binding against races for ~2s
            j=0
            while [ "$j" -lt 15 ]; do
                [ "$(getprop sys.usb.config)" = "fastboot" ] || exit 0
                udc="$(cat "$G/UDC" 2>/dev/null)"
                if [ -z "$udc" ] || [ "$udc" = "none" ] || [ ! -L "$G/configs/b.1/f1" ]; then
                    log "lost binding j=$j, rebind"
                    ffs_ready && bind_once
                fi
                # keep multi-function leftovers gone
                rm -f "$G/configs/b.1/f2" "$G/configs/b.1/f3" 2>/dev/null
                j=$((j + 1))
                usleep 150000 2>/dev/null || sleep 0.15
            done
            log "stable udc=$(cat $G/UDC 2>/dev/null) state=$(getprop sys.usb.state)"
            exit 0
        fi
        log "bind failed, retry"
    fi
    if [ "$svc" != "running" ]; then
        start fastbootd 2>/dev/null
    fi
    force_peripheral
    i=$((i + 1))
    usleep 100000 2>/dev/null || sleep 0.1
done

log "timeout waiting for ffs descriptors"
exit 1
