# YARP device tree for Lenovo Y900 13 (TB522FU)

联想拯救者 Y900 13（TB522FU，SM8750P）的 YARP 设备树。

YARP（Yet Another Recovery Project）由 [TWRP-Test](https://github.com/TWRP-Test)
基于 TWRP 开发；这个仓库只有本机型的设备树和本地修复，不含 YARP 本体。

## 状态

已在本机双槽实测：

- FBE 解密（PIN/密码）、触控、3840×2560 横屏显示
- 备份/恢复、fastbootd、MTP
- 修复冷启动时 ktz8869b 背光偏压探测时序导致的 CrashDump 重启循环

竖屏没做，OTG/microSD 还没验证。

## 编译

TWRP 16 源码树（twrp-16.0）sync 完成后：

```bash
export ALLOW_MISSING_DEPENDENCIES=true
source build/envsetup.sh
lunch twrp_TB522FU-bp2a-eng
unset USE_PORTRAIT
mka installclean && mka recoveryimage
```

产物 `out/target/product/TB522FU/recovery.img`，大小必须是 104857600 字节。

仓库里没有 vendor 库和固件，编译前先按
[docs/专有文件提取.md](docs/专有文件提取.md) 从自己的设备提取。

## 刷入

推荐 fastbootd，原厂系统就能用，不需要 root：

```bash
adb reboot fastboot
fastboot getvar is-userspace        # 应该是 yes
fastboot flash recovery_a recovery.img
fastboot flash recovery_b recovery.img
fastboot oem reboot-recovery
```

已 root 的话也可以直接写分区，记得带 `conv=fsync` 并读回校验：

```bash
adb push recovery.img /data/local/tmp/
adb shell "su -c 'dd if=/data/local/tmp/recovery.img of=/dev/block/by-name/recovery_a bs=1048576 conv=fsync'"
```

刷之前先备份原厂 recovery；刷坏了进 9008 用 EDL 写回。完整步骤见
[docs/安装与救砖.md](docs/安装与救砖.md)。

## 注意

- 需要解锁 Bootloader。锁机不要刷：testkey 签名的 recovery 过不了联想 vbmeta。
- 镜像只带 ramdisk（kernel_size=0），内核跟你的原厂固件走；2.5.10.x 已验证，
  更老的 2.0.x 没试过。
- 仓库不含任何联想/高通的二进制；这是合规要求，不是漏传。
  `recovery/root/vendor/etc/` 下少量必需文本配置随仓库提供（自写的
  `init/mojito-recovery.rc`、ueventd/VINTF 等），见
  [docs/专有文件提取.md](docs/专有文件提取.md)。

## 致谢

设备树基于 [lanweikayu/android_device_lenovo_TB522FU](https://github.com/lanweikayu/android_device_lenovo_TB522FU)，
再往上是 polygraphene 的 Y700 四代设备树。完整来源和提交见
[THIRD_PARTY.md](THIRD_PARTY.md)。

## 许可

设备树代码 Apache-2.0，见 [LICENSE](LICENSE)。
YARP/TWRP 本体是 GPL，见 [NOTICE](NOTICE)。
