# YARP Recovery for Lenovo Y900 13（TB522FU）

> 设备：联想拯救者 Y900 13（认证型号 TB522FU，项目代号 mojito）
> SoC：Qualcomm SM8750P
> 基座：TWRP 16 / gui2（YARP recovery），横屏 3840×2560
> 状态：**已完成并双槽实机验证**（2026-12-06）

> **YARP 本体不是本项目开发的**：YARP（Yet Another Recovery Project）由
> [TWRP-Test](https://github.com/TWRP-Test) 组织基于 TWRP 开发；
> 本仓库只包含 TB522FU 的设备树与本地修复。

## 这是什么

一套面向 TB522FU 的 YARP（TWRP gui2）recovery：保留 TWRP 的完整能力
（解密、触控、备份/恢复、fastbootd、MTP），并修复了本机型上会导致
**CrashDump 重启循环**的背光驱动时序问题。

## 最终产物

| 项 | 值 |
|---|---|
| 镜像 | `YARP-4.0.0-16-TB522FU-yarp-local-landscape-v7-20261206.img` |
| 大小 | 104,857,600 字节（与 recovery 分区精确一致） |
| SHA-256 | `3a8e2b5ae29758a23aa4fa0f443c06a368d30a25fff111496168384e94820933` |
| 验证 | 双槽刷入、FBE 解密、触控/显示、备份/恢复、fastbootd、MTP |

> 镜像分发与源码仓分开决策；本仓库资料不包含镜像文件。

## 核心修复

- **ktz8869b 背光偏压探测时序**：recovery 启动前等待 `/sys/class/leds/ktz8869b`
  就绪（15 秒超时兜底），避免首次 DRM commit 踩到未探测完成的 I2C client。
  设备树提交 `db7b31f`；根因取证见 `成果与验证.md`。
- recovery ramdisk 的 VINTF manifest（gatekeeper/weaver 等）与安全服务隔离
  （`/twrplib`）。
- EDL programmer 改用设备固件包自带的 `xbl_s_devprg_ns.melf`（不随仓库分发）。

## 文档

- `成果与验证.md`：根因分析与实机验证证据。
- `分发说明.md`：刷入/救砖步骤（fastbootd、root dd、9008 EDL）。
- `许可与合规.md`：上游来源、许可、必须排除的专有文件、AI 协作声明。
- `发布清单.md`：公开仓库的合规检查项。

## 许可

- 本项目设备树代码：Apache-2.0（沿用上游设备树）。
- 基于 TWRP-Test / Team Win Recovery（GPL）与 lanweikayu 的设备树（Apache-2.0）；
  保留原作者与提交历史。
- **不包含**任何联想/高通专有二进制或固件；详见 `许可与合规.md`。

## AI 协作声明

本项目由设备所有者主导决策与全部真机操作，两位 AI 协作者参与实现：

- **GLM-5.3-Flash**：YARP 构建/移植/根因修复（设备树提交含
  `Co-Authored-By: GLM-5.3-Flash`）。
- **DeepSeek Flash**（两次会话）：后续实验、产品/UEFI 线与资料整理。

AI 参与的提交按实际模型署名；不伪造人类署名。
