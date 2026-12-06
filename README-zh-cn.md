# 联想拯救者 Y900 13 TB522FU 的 TWRP 设备树

[English](README.md)

适用于联想拯救者 Y900 13、项目代号 `mojito` 的 TWRP。

维护者：`coolapk@lwky`

## 参考项目

本设备树基于联想 Y700 四代的原始 TWRP 设备树制作：

- [Y700 四代 TB322FC 的 TWRP](https://github.com/polygraphene/android_device_lenovo_TB322FC)

## 自行构建

### 环境要求

- 64 位 Linux 构建环境
- Git 和 Android `repo` 工具
- 编译 AOSP 所需的常规依赖包
- 足够存放 Android 16 源码及编译输出的磁盘空间

### 同步源码

新建工作目录并同步未经修改的 TWRP-Test Android 16 官方源码：

```shell
mkdir -p twrp
cd twrp
repo init --depth=1 -u https://github.com/TWRP-Test/platform_manifest_twrp_aosp.git -b twrp-16.0
repo sync
```

不要将 `bootable/recovery` 替换为设备专用 fork。

### 添加设备树

将本仓库克隆或复制到 TWRP 源码中的以下准确路径：

```text
device/lenovo/TB522FU
```

从远程仓库克隆时可使用：

```shell
mkdir -p device/lenovo
git clone <本仓库地址> device/lenovo/TB522FU
```

完成后应能找到以下产品配置文件：

```text
device/lenovo/TB522FU/AndroidProducts.mk
device/lenovo/TB522FU/twrp_TB522FU.mk
```

### 准备编译环境

在已同步的 TWRP 源码根目录中执行：

```shell
export ALLOW_MISSING_DEPENDENCIES=true
source build/envsetup.sh
lunch twrp_TB522FU-bp2a-eng
```

lunch 命令必须包含 `bp2a` release 配置。Android 16 源码不接受较短的
`lunch twrp_TB522FU-eng` 目标。

### 构建横屏版

横屏是默认配置并已通过实机验证。先清除竖屏变量，再清理上一个变体的安装输出并构建：

```shell
unset USE_PORTRAIT
lunch twrp_TB522FU-bp2a-eng
mka installclean
mka recoveryimage
```

生成的镜像位于：

```text
out/target/product/TB522FU/recovery.img
```

构建另一变体前，应先将横屏镜像保存到 `out/target/product` 之外：

```shell
mkdir -p builds
cp out/target/product/TB522FU/recovery.img \
    "builds/TWRP-3.7.1_16-TB522FU-coolapk@lwky-landscape.img"
```

### 构建竖屏版

竖屏版使用 `portrait_hdpi`、270 度旋转以及已通过 TB522FU 实机验证的触控映射。
设置 `USE_PORTRAIT=true`，重新载入产品配置，清理安装输出后构建：

```shell
export USE_PORTRAIT=true
lunch twrp_TB522FU-bp2a-eng
mka installclean
mka recoveryimage USE_PORTRAIT=true
```

保存竖屏镜像并清除环境变量：

```shell
cp out/target/product/TB522FU/recovery.img \
    "builds/TWRP-3.7.1_16-TB522FU-coolapk@lwky-portrait.img"
unset USE_PORTRAIT
```

两个变体使用相同的输出路径，因此未提前复制横屏镜像时，竖屏构建会将其覆盖。
`mka installclean` 只清理已安装的产品文件并保留编译对象缓存，适合在两个主题间切换。

### 验证镜像

每次构建完成后，在重命名或刷入镜像之前检查大小、SHA-256 和 AVB 元数据：

```shell
stat --format='%s bytes' out/target/product/TB522FU/recovery.img
sha256sum out/target/product/TB522FU/recovery.img
python3 external/avb/avbtool.py verify_image \
    --image out/target/product/TB522FU/recovery.img \
    --key external/avb/test/data/testkey_rsa4096.pem
```

镜像大小必须正好为 `104857600` 字节。成功的编译会以
`build completed successfully` 结束，并在上述路径生成已签名镜像。

## 预编译镜像

预编译的 Recovery 镜像可从
[Releases](https://github.com/lanweikayu/android_device_lenovo_TB522FU/releases) 下载。

```text
TWRP-3.7.1_16-TB522FU-landscape.img
  大小：    104857600 字节

TWRP-3.7.1_16-TB522FU-portrait.img
  大小：    104857600 字节
```

## 功能状态

已验证：

- [X] ADB
- [X] 备份和恢复
- [X] 数据解密
- [X] 屏幕显示
- [X] SD卡
- [X] 镜像刷入
- [X] 横屏主题
- [X] 分区挂载
- [X] 竖屏主题
- [X] 触控
- [X] USB OTG
- [X] Fastbootd

## Bug 修复

- 现在可以正常解压 ZIP64 归档中单个大于 4 GB 的条目（`unzip -p`）。原版
  `unzip`（`system/libziparchive` 提供的 ziptool）会先把整个未压缩条目分配
  到内存再写回 stdout，内存不足时触发 `bad_alloc`/OOM，导致输出截断。设备树
  通过 `BOARD_RECOVERY_IMAGE_PREPARE` 安装了基于 `7za` 的 `unzip` 包装脚本，
  以流式方式解压 ZIP64 条目，`unzip -p package.zip images/super.img.zst`
  可以输出完整内容且退出码可靠。

## 设备信息

- 平台：Qualcomm `sun` / SM8750P
- 内核：arm64，4 KiB 页大小
- 屏幕：双 DSI，原生横屏 3840x2560，400 dpi
- 分区：Virtual A/B，具有独立的 `recovery_a` 和 `recovery_b`
- Recovery 分区大小：104857600 字节

## 刷入方法

联想在该 TB522FU 固件中禁用了 bootloader fastboot。Recovery 只能通过用户空间
fastbootd 或 Qualcomm 9008 EDL 模式刷入。不要使用 `adb reboot bootloader`，并且在
`fastboot getvar is-userspace` 未返回 `yes` 时绝对不要执行刷入命令。

刷入前请为两个原厂 Recovery 槽位保留经过校验的备份。Recovery 镜像无法启动时，
可能只能通过 Qualcomm 9008 模式恢复。

### 通过 fastbootd 刷入

电脑端应使用较新的 Android platform-tools。

1. 从 Android 或可正常工作的 Recovery 进入 fastbootd：

```shell
adb reboot fastboot
```

2. 确认电脑识别设备，并确认当前接口确实是用户空间 fastbootd：

```shell
fastboot devices
fastboot getvar is-userspace
```

第二条命令必须返回 `yes`。如果返回 `no`，请立即停止。

3. 选择横屏或竖屏镜像并刷入两个 Recovery 槽位：

```shell
RECOVERY_IMAGE="builds/TWRP-3.7.1_16-TB522FU-coolapk@lwky-landscape.img"
fastboot flash recovery_a "$RECOVERY_IMAGE"
fastboot flash recovery_b "$RECOVERY_IMAGE"
fastboot reboot recovery
```

需要竖屏版时替换为竖屏镜像文件名。也可以只刷写一个槽位，此时另一个槽位会保留
原有 Recovery。

### 通过 Qualcomm 9008 和 qdlrs 刷入

该方法参考 Y700 四代原项目教程，通过 UFS 物理分区直接写入 Recovery。使用
Qualcomm 的 [qdlrs](https://github.com/qualcomm/qdlrs)，或下载
[polygraphene 发布的 Windows 版本](https://github.com/polygraphene/qdlrs/releases)。

所需的 9008 programmer 已包含在设备树中：

```text
device/lenovo/TB522FU/xbl_s_devprg_ns.melf
```

使用前请核对：

```text
大小：    1705932 字节（来自 ZUX OS 2.5.10.076 固件包，替换原 Y700 四代版本）
SHA-256 来自 firmware_TZ_2.5.10.076 取证
SHA-256：72c7b57d6394607625830d4c202e434b009114e13d99c631eadb3b5a68008d06
```

TB522FU 的 Recovery 分区位于 UFS physical partition index `4`：

```text
recovery_a -> /dev/block/sde26
recovery_b -> /dev/block/sde59
```

Windows 操作步骤：

1. 必要时安装 Qualcomm 9008 驱动。
2. 将 `qdl-rs-windows-x64.exe`、`xbl_s_devprg_ns.melf` 和准备刷入的 Recovery
   镜像放在同一目录。
3. 进入 9008 模式。Android 或 TWRP 的 ADB 可用时执行 `adb reboot edl`。
4. 在设备管理器中找到 `Qualcomm HS-USB QDLoader 9008` 对应的 `COM<number>`。
5. 在 qdlrs 所在目录打开终端，依次写入两个 Recovery 槽位：

```powershell
.\qdl-rs-windows-x64.exe --loader-path "xbl_s_devprg_ns.melf" --storage-type ufs --backend serial --dev-path COM<number> --phys-part-idx 4 write recovery_a "TWRP-3.7.1_16-TB522FU-coolapk@lwky-landscape.img"

.\qdl-rs-windows-x64.exe --loader-path "xbl_s_devprg_ns.melf" --storage-type ufs --backend serial --dev-path COM<number> --phys-part-idx 4 write recovery_b "TWRP-3.7.1_16-TB522FU-coolapk@lwky-landscape.img"

.\qdl-rs-windows-x64.exe --loader-path "xbl_s_devprg_ns.melf" --storage-type ufs --backend serial --dev-path COM<number> --phys-part-idx 4 reset
```

刷入竖屏版时替换为竖屏镜像文件名。不要修改 `--phys-part-idx 4`，错误的物理分区编号
可能覆盖其他固件分区。

## 致谢

- [android_device_lenovo_TB322FC](https://github.com/polygraphene/android_device_lenovo_TB322FC) - 本项目所基于的联想 Y700 四代原始设备树。
- [TWRP-Test](https://github.com/TWRP-Test/platform_manifest_twrp_aosp)
- [twrp_device_oplus_sm87xx](https://github.com/kmiit/twrp_device_oplus_sm87xx) - Y700 四代项目所参考的上游基础设备树。
- [twrp_device_xiaomi_sm8750_thales](https://github.com/YuKongA/twrp_device_xiaomi_sm8750_thales)
- [TWRP](https://twrp.me/)
- [qdlrs](https://github.com/qualcomm/qdlrs)
