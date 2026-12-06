# 第三方来源与许可（YARP）

## 0. YARP 本体（**非本项目开发**）

**YARP = Yet Another Recovery Project**，由 **TWRP-Test 组织**
（<https://github.com/TWRP-Test>）开发与维护，基于 Team Win Recovery Project
（TWRP）。本项目**只提供 TB522FU 的设备树与本地修复**，不包含、也不声称拥有
YARP 本体的版权。

- 源码：`TWRP-Test/android_bootable_recovery`（twrp-16.0，`@06dee256`）等，
  作者与提交历史以该组织仓库为准（例如 gui2 提交作者 柒柒喵 等）。
- 许可：GPL（见其 NOTICE）。
- 本项目对 YARP 的适配以设备树/补丁形式单独提交，不混入上游代码。

## 1. 构建链

| 项目 | 仓库 / 提交 | 作用 | 许可 |
|---|---|---|---|
| Team Win Recovery Project (TWRP) | 上游项目；recovery 源码经 TWRP-Test 分支 | recovery 本体 | GPL（见其 NOTICE） |
| TWRP-Test `android_bootable_recovery` | `@06dee256`（twrp-16.0，2026-11-29） | recovery 源码（gui2） | GPL |
| TWRP-Test `platform_manifest_twrp_aosp` | `@814b553`（twrp-16.0） | repo manifest | Apache-2.0 等（各项目） |
| AOSP | `android-16.0.0_r1` | 基础平台 | Apache-2.0 等 |
| TWRP-Test `android_external_lvgl` | twrp-16.0 分支 | gui2 的 LVGL | 见其仓库 |
| TWRP-Test `android_vendor_twrp` | twrp-16.0 分支 | vendor 配置 | 见其仓库 |

## 2. 设备树衍生链

| 项目 | 提交 | 说明 | 许可 |
|---|---|---|---|
| `lanweikayu/android_device_lenovo_TB522FU` | `2ed9572` | **本设备树的直接基线**（fork 来源，维护者 coolapk@lwky） | Apache-2.0 |
| `polygraphene/android_device_lenovo_TB322FC` | 见其仓库 | Y700 四代设备树（上述项目的上游） | 见其仓库 |
| `kmiit/twrp_device_oplus_sm87xx` | 见其仓库 | 上游链的基底 | 见其仓库 |

## 3. 同平台参考（仅参考思路，未复制代码）

| 项目 | 提交 | 参考点 |
|---|---|---|
| `xiaomi-pad-8-pro-development/android_device_xiaomi_piano-recovery` | `9241d7c` | YARP 打包与补丁策略 |
| `YuKongA/twrp_device_xiaomi_sm8750_thales` | `ba8dc259` | SM8750 同平台设备树结构 |
| `ElDavoo/twrp_device_xiaomi_apollo` | `c6178626` | YARP 解密栈（FBE/metadata/wrappedkey）行为 |

## 4. 工具（不随本仓库分发）

| 项目 | 许可 | 用途 |
|---|---|---|
| `bkerler/edl` | GPL-3.0 | 9008 EDL 救砖（`edl.py` + 本机固件 programmer） |
| Android platform-tools（adb/fastboot） | Apache-2.0 | 刷写/调试 |

## 5. 原厂内容（不随本仓库分发）

联想/高通/Novatek 的固件、vendor 库、HAL 二进制、触摸固件与 EDL programmer
（`xbl_s_devprg_ns.melf`）属于原厂资产；构建前由用户从自己的设备/固件包提取
（见 `docs/专有文件提取.md`）。

## 6. 本项目修改

设备树/脚本的本地修改以 Apache-2.0 提交（保留上游文件的原有 SPDX）；
修复内容见 `docs/ktz8869b-重启循环.md`。
