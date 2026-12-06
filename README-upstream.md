# TWRP device tree for Lenovo Legion Y900 13 TB522FU

[简体中文](README-zh-cn.md)

TWRP build for Lenovo Legion Y900 13, project `mojito`.

Maintainer: `coolapk@lwky`

## Reference project

This device tree is based on the original TWRP device tree for Lenovo Y700 gen4:

- [TWRP for Y700 gen4 TB322FC](https://github.com/polygraphene/android_device_lenovo_TB322FC)

## Build it yourself?

### Requirements

- A 64-bit Linux build environment
- Git and the Android `repo` tool
- The normal packages required to build AOSP
- Enough free storage for the Android 16 source and build output

### Sync the source

Create a new working directory and sync the unmodified official TWRP-Test
Android 16 source:

```shell
mkdir -p twrp
cd twrp
repo init --depth=1 -u https://github.com/TWRP-Test/platform_manifest_twrp_aosp.git -b twrp-16.0
repo sync
```

Do not replace `bootable/recovery` with a device-specific fork.

### Add the device tree

Clone or copy this repository to the following exact path inside the source
tree:

```text
device/lenovo/TB522FU
```

For example, when cloning from a remote repository:

```shell
mkdir -p device/lenovo
git clone <this-repository-url> device/lenovo/TB522FU
```

The product files should then exist at:

```text
device/lenovo/TB522FU/AndroidProducts.mk
device/lenovo/TB522FU/twrp_TB522FU.mk
```

### Prepare the build environment

Run these commands from the root of the synced TWRP source tree:

```shell
export ALLOW_MISSING_DEPENDENCIES=true
source build/envsetup.sh
lunch twrp_TB522FU-bp2a-eng
```

The lunch command must include the `bp2a` release configuration. The shorter
`lunch twrp_TB522FU-eng` target is not valid for this Android 16 tree.

### Build the landscape theme

Landscape is the default and tested configuration. Explicitly clear the
portrait variable, remove installed output from any previous variant, and
build the recovery image:

```shell
unset USE_PORTRAIT
lunch twrp_TB522FU-bp2a-eng
mka installclean
mka recoveryimage
```

The generated image is:

```text
out/target/product/TB522FU/recovery.img
```

Preserve it outside `out/target/product` before building the other variant:

```shell
mkdir -p builds
cp out/target/product/TB522FU/recovery.img \
    "builds/TWRP-3.7.1_16-TB522FU-coolapk@lwky-landscape.img"
```

### Build the portrait theme

The portrait variant uses `portrait_hdpi`, rotation 270 degrees, and the
portrait touch mapping validated on TB522FU. Export `USE_PORTRAIT=true`, reload
the product configuration, clean the installed files, and rebuild:

```shell
export USE_PORTRAIT=true
lunch twrp_TB522FU-bp2a-eng
mka installclean
mka recoveryimage USE_PORTRAIT=true
```

Preserve the portrait image:

```shell
cp out/target/product/TB522FU/recovery.img \
    "builds/TWRP-3.7.1_16-TB522FU-coolapk@lwky-portrait.img"
unset USE_PORTRAIT
```

Both variants use the same output path, so failing to copy the first image
before the second build will overwrite it. `mka installclean` removes installed
product files but keeps the compiled object cache, making it suitable when
switching between the two themes.

### Verify the image

Before renaming or flashing each freshly built image, verify its size and AVB
metadata:

```shell
stat --format='%s bytes' out/target/product/TB522FU/recovery.img
sha256sum out/target/product/TB522FU/recovery.img
python3 external/avb/avbtool.py verify_image \
    --image out/target/product/TB522FU/recovery.img \
    --key external/avb/test/data/testkey_rsa4096.pem
```

The image size must be exactly `104857600` bytes. A successful build ends with
`build completed successfully` and places the signed image at the path above.

## Pre-built Images

Pre-built recovery images are available from
[Releases](https://github.com/lanweikayu/android_device_lenovo_TB522FU/releases).

```text
TWRP-3.7.1_16-TB522FU-landscape.img
  Size:    104857600 bytes

TWRP-3.7.1_16-TB522FU-portrait.img
  Size:    104857600 bytes
```

## Features

Works:

- [X] ADB
- [X] Backup and restore
- [X] Decryption
- [X] Display
- [X] SDcard
- [X] Flashing
- [X] Landscape theme
- [X] Partition mounting
- [X] Portrait theme
- [X] Touch
- [X] USB OTG
- [X] Fastbootd

### Bug fixes

- Unzip of single ZIP64 entries larger than 4 GB (`unzip -p`) now works. The
  stock `unzip` (ziptool from `system/libziparchive`) allocates the entire
  uncompressed entry in RAM before writing it to stdout, which fails with
  `bad_alloc`/OOM and truncates entries above the available memory. The device
  tree now installs a `7za`-based `unzip` wrapper (via
  `BOARD_RECOVERY_IMAGE_PREPARE`) that streams ZIP64 entries, so
  `unzip -p package.zip images/super.img.zst` produces complete output with a
  reliable exit code.

## Device information

- Platform: Qualcomm `sun` / SM8750P
- Kernel: arm64, 4 KiB pages
- Display: dual-DSI 3840x2560 native landscape, 400 dpi
- Partitions: Virtual A/B with dedicated `recovery_a` and `recovery_b`
- Recovery partition size: 104857600 bytes

## To use it:

Lenovo has disabled bootloader fastboot on this TB522FU firmware. Recovery can
only be flashed through userspace fastbootd or Qualcomm 9008 EDL mode. Do not
use `adb reboot bootloader`, and do not run a flash command unless
`fastboot getvar is-userspace` reports `yes`.

Keep verified backups of both stock recovery slots before flashing. A failed
recovery image may require Qualcomm 9008 mode to restore the device.

### Flash via fastbootd

Use a recent Android platform-tools package on the host computer.

1. Boot the tablet into fastbootd from Android or a working recovery:

```shell
adb reboot fastboot
```

2. Confirm that the host detects the tablet and that the interface is
   userspace fastbootd:

```shell
fastboot devices
fastboot getvar is-userspace
```

The second command must report `yes`. If it reports `no`, stop immediately.

3. Select the landscape or portrait image and flash both recovery slots:

```shell
RECOVERY_IMAGE="builds/TWRP-3.7.1_16-TB522FU-coolapk@lwky-landscape.img"
fastboot flash recovery_a "$RECOVERY_IMAGE"
fastboot flash recovery_b "$RECOVERY_IMAGE"
fastboot reboot recovery
```

Replace the filename with the portrait image when required. Flashing one slot
is also possible, but the other slot will keep its previous recovery image.

### Flash with Qualcomm 9008 and qdlrs

This method follows the original Y700 gen4 instructions and writes the UFS
recovery partitions directly. Use Qualcomm's
[qdlrs](https://github.com/qualcomm/qdlrs), or the Windows build published in
[polygraphene/qdlrs releases](https://github.com/polygraphene/qdlrs/releases).

The required programmer is included in this device tree:

```text
device/lenovo/TB522FU/xbl_s_devprg_ns.melf
```

Verify it before use:

```text
Size:    1705932 bytes
SHA-256: 72c7b57d6394607625830d4c202e434b009114e13d99c631eadb3b5a68008d06
```

The TB522FU recovery partitions are on UFS physical partition index `4`:

```text
recovery_a -> /dev/block/sde26
recovery_b -> /dev/block/sde59
```

On Windows:

1. Install the Qualcomm 9008 driver if necessary.
2. Put `qdl-rs-windows-x64.exe`, `xbl_s_devprg_ns.melf`, and the selected
   recovery image in the same directory.
3. Enter 9008 mode. From a working Android or TWRP ADB session, use
   `adb reboot edl`.
4. Find `COM<number>` for `Qualcomm HS-USB QDLoader 9008` in Device Manager.
5. Open a terminal in the qdlrs directory and write both recovery slots:

```powershell
.\qdl-rs-windows-x64.exe --loader-path "xbl_s_devprg_ns.melf" --storage-type ufs --backend serial --dev-path COM<number> --phys-part-idx 4 write recovery_a "TWRP-3.7.1_16-TB522FU-coolapk@lwky-landscape.img"

.\qdl-rs-windows-x64.exe --loader-path "xbl_s_devprg_ns.melf" --storage-type ufs --backend serial --dev-path COM<number> --phys-part-idx 4 write recovery_b "TWRP-3.7.1_16-TB522FU-coolapk@lwky-landscape.img"

.\qdl-rs-windows-x64.exe --loader-path "xbl_s_devprg_ns.melf" --storage-type ufs --backend serial --dev-path COM<number> --phys-part-idx 4 reset
```

Use the portrait filename instead when flashing the portrait build. Do not
change `--phys-part-idx 4`; writing the wrong physical partition can damage
unrelated firmware partitions.

## Acknowledgment

- [android_device_lenovo_TB322FC](https://github.com/polygraphene/android_device_lenovo_TB322FC) - Original Lenovo Y700 gen4 device tree used as the base for this project.
- [TWRP-Test](https://github.com/TWRP-Test/platform_manifest_twrp_aosp)
- [twrp_device_oplus_sm87xx](https://github.com/kmiit/twrp_device_oplus_sm87xx) - Upstream base referenced by the Y700 gen4 project.
- [twrp_device_xiaomi_sm8750_thales](https://github.com/YuKongA/twrp_device_xiaomi_sm8750_thales)
- [TWRP](https://twrp.me/)
- [qdlrs](https://github.com/qualcomm/qdlrs)
