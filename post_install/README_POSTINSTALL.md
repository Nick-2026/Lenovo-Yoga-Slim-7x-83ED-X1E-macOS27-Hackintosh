# macOS 系统侧配套组件安装指南（Post-Install）

在骁龙 X Elite（Yoga Slim 7x）上，**EFI 负责引导 XNU 内核与原生 kext，进入 macOS 桌面后还需安装对应的用户态渲染插件、守护进程与配套应用**，才能发挥出完整的 90 Hz Metal 桌面加速、四扬声器主动分频与 1 秒干净关机体验。

---

## 1. 必装：关机 / 重启防卡死守护（`com.x1e.shutdown-unmount`）

- **出处**：移植自 [`mccding/Snapdragon8Elite-Hackintosh#29`](https://github.com/mccding/Snapdragon8Elite-Hackintosh/pull/29)，已纳入 [`iicto/Snapdragon-Hackintosh`](https://github.com/iicto/Snapdragon-Hackintosh) Wave 5B。
- **作用**：在关机/重启触发 `SIGTERM` 时 1 秒内主动卸载 FSKit/LIFS 卷并结束空闲 `fskit` 扩展，彻底消除 26C60 关机卡死与 `.shutdownStall` 报告。
- **安装命令**（在 Yoga Slim 7x 的 macOS 终端执行）：
  ```bash
  sudo bash post_install/x1e-shutdown-unmount/install.sh
  # 验证常驻状态：
  launchctl print system/com.x1e.shutdown-unmount | grep -E "state =|pid ="
  ```

---

## 2. 必装：Adreno X1-85 原生 Metal 桌面加速插件（双模共存）

本工程内置的 26C60 内核支持 **`x1e-native-metal=1`**（NativeMetal V2）与 **`x1e-native-metal=2`**（TurnipMetal v2，Metal 3 & 4，真机 358/358 全绿）双模并行共存，可在 UniXNU 启动菜单一键切换，互不覆盖：

### 2.1 Mode 1：`NativeAdrenoMetalV2.bundle`（默认 `macos` 入口）
- **出处**：[`UniXNU/NativeMetal`](https://github.com/UniXNU/NativeMetal) + [`Mesa`](https://gitlab.freedesktop.org/mesa/mesa) `ir3` + [`iicto/Snapdragon-Hackintosh`](https://github.com/iicto/Snapdragon-Hackintosh/tree/unified-20261230)（`tools/stage4-native-metal/`，含 Wave 3A–5A 无锁 Rust 后端、WG256 计算着色器、RenderBox `_RB4` 写回、D32S8 S8 平面视图、Volatile 一致性回收，以及 `2027-01-01` `8f1d883`/`650d955` 迁入的 PR `#182`/`#183`/`#239` 增量）。
- **构建与安装**：请按 [`iicto/Snapdragon-Hackintosh`](https://github.com/iicto/Snapdragon-Hackintosh) 中 `tools/stage4-native-metal/build-bundle-on-mac.sh` 与 `tools/macos/install-native-metal.sh` 在本机编译安装。
- **切换生效提示**：备份旧版并原子替换 `/Library/GPUBundles/NativeAdrenoMetalV2.bundle` 后，建议使用 `sudo launchctl kickstart -k system/com.apple.WindowServer`（部分场景下 `killall WindowServer` 不会终止旧进程），并通过 `sudo lsof -p $(pgrep -x WindowServer) | grep NativeAdrenoMetalV2` 核对 inode 与文件大小已切换至新产物。

### 2.2 Mode 2：`TurnipMetal.bundle`（`macos-turnip` 入口，Metal 3 & 4 推荐）
- **出处**：基于 [`yzddmr6/TurnipMetal`](https://github.com/yzddmr6/TurnipMetal) 移植至 Adreno X1-85（`0x43050c01`）的 [`iicto/TurnipMetal-X1E`](https://github.com/iicto/TurnipMetal-X1E)，配合 [`iicto/Snapdragon-Hackintosh`](https://github.com/iicto/Snapdragon-Hackintosh)（`unified-20261226`）的 4 环硬件适配层与 GPU_SMMU PRR 支持，在 Yoga Slim 7x 真机达成 **`metal-conformance` 358/358 (100%) 全绿** 与 **407.3M rays/s** 硬件光线追踪。
- **安装命令**（从 `iicto/TurnipMetal-X1E` 编译出 `TurnipMetal.bundle` 后，在 macOS 终端运行）：
  ```bash
  # 自动备份旧版、保留 Mode 1 的 NativeAdrenoMetalV2.bundle，并将 libAdrenoCompiler.dylib
  # 放至 /System/Library/Caches/TurnipMetal/ 以满足 MTLCompilerService 沙箱读取（免改 SSV）：
  sudo bash tools/install-macos-turnip.sh --bundle /path/to/TurnipMetal.bundle

  # 如需卸载（同样无损保留 Mode 1）：
  sudo bash tools/install-macos-turnip.sh --uninstall
  ```

---

## 3. 推荐配套开源 APP 与音频扩展

| 组件 | 开源仓库出处 | 作用 |
| :--- | :--- | :--- |
| **X1EControlBar** | [`iicto/Lenovo-Yoga-Slim-7x-X1EControlBar`](https://github.com/iicto/Lenovo-Yoga-Slim-7x-X1EControlBar) | 原生菜单栏控制中心：PMIC 限充、EC63 静音温控、PLD 硬件分路功耗曲线、音效与降噪麦控制 |
| **X1EAudio-MicNS** | [`iicto/X1EAudio-MicNS`](https://github.com/iicto/X1EAudio-MicNS) | CoreAudio HAL 驱动：四扬声器 DSP V2.1 主动分频 + RNNoise AI 降噪麦（0.15s 热调） |
| **X1E Camera Extension** | [`sqlsec/Snapdragon-Hackintosh`](https://github.com/sqlsec/Snapdragon-Hackintosh) (`tools/stage5-camera/`) | OV02C10 前置摄像头 CMIO 扩展与查看器 |
| **X1ERoundedCorners / 灵动岛 / 矮菜单栏** | [`sqlsec/Snapdragon-Hackintosh`](https://github.com/sqlsec/Snapdragon-Hackintosh) (`tools/macos/`) | 内置 OLED 屏幕圆角、按需灵动岛与 35 pt 压缩菜单栏（可选） |

---

## 4. `post_install/launchdaemons/` 可选开源守护配置说明

本目录随附自上游整理的纯净系统级 LaunchDaemon 模板（无个人路径、无设备硬编码）：
- `com.x1e.clock-floor.plist` + `x1e-clock-floor.sh`：校准跨重启系统时钟下限。
- `com.x1e.smc-enable.plist` + `x1e-smc-boot.sh`：开机初始化软件 SMC 电池与温控接口。
- `org.x1e.display-ready.plist` + `x1e-display-ready.sh`：桌面就绪后解除 `macos-dp` 启动看门狗。
- `org.x1e.dp0.plist`：搭配 `x1e-dp0d` 使用的 USB-C 外屏热插拔守护配置。
