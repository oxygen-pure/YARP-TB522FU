#!/system/bin/sh
#
# Gate the recovery UI on the backlight-bias driver (ktz8869b) probe.
#
# The Lenovo kernel (6.6.139-android15-8-ab16023396) panics inside
# lcd_bl_bias_write_byte [ktz8869b] -> dev_warn -> __dev_printk when the
# panel is enabled before the ktz8869b bias IC client has probed: the
# first drm commit (crtc_commit) calls dsi_panel_set_backlight on a stale
# client pointer (NULL deref at +0xa8, Oops -> CrashDump loop). The probe
# order and i2c bus numbering vary per boot, which makes the race
# probabilistic; the ktz8869b LED class node only appears once its client
# is bound, so waiting for it removes the race deterministically.
#
i=0
while [ ! -d /sys/class/leds/ktz8869b ] && [ $i -lt 150 ]; do
    sleep 0.1
    i=$((i + 1))
done
# let the probe bookkeeping settle before the first panel enable
sleep 0.3
exec /system/bin/recovery
