#!/system/bin/sh

attempts=0
while [ -z "$(getprop fstab.additional)" ] && [ "$attempts" -lt 300 ]; do
    sleep 0.1
    attempts=$((attempts + 1))
done

if [ -z "$(getprop fstab.additional)" ]; then
    setprop twrp.crypto.services.error fstab_timeout
    exit 1
fi

attempts=0
while grep -q " /vendor " /proc/mounts && [ "$attempts" -lt 300 ]; do
    sleep 0.1
    attempts=$((attempts + 1))
done

if grep -q " /vendor " /proc/mounts; then
    setprop twrp.crypto.services.error vendor_unmount_timeout
    exit 1
fi

setprop twrp.crypto.services.ready true
