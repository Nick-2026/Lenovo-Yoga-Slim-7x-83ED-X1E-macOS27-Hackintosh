# Lenovo Yoga Slim 7x (83ED) — Snapdragon X Elite (X1E-78-100) macOS 27.3 Hackintosh EFI

<p align="center">
  <img src="https://img.shields.io/badge/Bootloader-UniXNU%20%2B%20DarwinBoot-blue.svg" alt="UniXNU">
  <img src="https://img.shields.io/badge/macOS-27.3%20(26C60%20ARM64)-success.svg" alt="macOS 27.3">
  <img src="https://img.shields.io/badge/SoC-Snapdragon%20X%20Elite%20(X1E--78--100)-orange.svg" alt="Snapdragon X Elite">
  <img src="https://img.shields.io/badge/GPU-Adreno%20X1--85%20(NativeMetal%20V2)-red.svg" alt="Adreno X1-85">
  <img src="https://img.shields.io/badge/Display-14.5%22%203K%20OLED%2090Hz%20HDR-brightgreen.svg" alt="3K OLED 90Hz">
  <img src="https://img.shields.io/badge/Deep%20Sleep-~1.37W%20(APSS%2099.89%25)-blueviolet.svg" alt="Deep Sleep">
</p>

本仓库为 **联想 Yoga Slim 7x Gen 9（型号 `83ED` / 高通骁龙 X Elite `X1E-78-100` / 32 GB LPDDR5X / 三星 3K 90Hz OLED）** 整理并经实机全链路验收的 **macOS 27.3（Build `26C60`，Darwin `27.3.0 ARM64`）UniXNU EFI 引导配置与系统侧配套增强工程**（基于 **Wave 5B + 深度睡眠 R4.1** 实机成果）。

> [!IMPORTANT]
> **开源使用前必读（架构边界、三码脱敏与合规声明）**：
> 1. **非 x86 OpenCore 架构**：骁龙 X Elite 为原生 ARM64 平台，启动链为 `原厂 Insyde UEFI → UniXNU 引导菜单 → DarwinBoot → XNU 12377.121.6 (EL1 / Gunyah EL2) + 原生 kext`，目录位于 `EFI/UniXNU/` 而非 `EFI/OC/`。
> 2. **零个人三码与零闭源大文件**：在 UniXNU 架构下，序列号（`X1E_SERIAL`）、主板码（`X1E_MLB`）、芯片唯一标识（`X1E_ECID`）、Wi-Fi/蓝牙 MAC 前缀及本机 APFS UUID 均直接编译烘焙在 `kc-x1e.macho.adt` 中；而 `kc-x1e.macho.gpuaddon` 可能包含明文 Wi-Fi 凭证 `join.txt` 与高通专有固件。**本仓库已彻底排除任何个人三码、实机 `.adt` 以及 Apple / Qualcomm / Lenovo 闭源二进制**，请务必先运行 `python3 tools/gen-identity.py` 生成你自己的唯一身份，并按 [EFI/UniXNU/Payloads/README.md](EFI/UniXNU/Payloads/README.md) 在本机 Linux 构建环境从 [`iicto/Snapdragon-Hackintosh`](https://github.com/iicto/Snapdragon-Hackintosh) 编译专属 Payload。
> 3. **EFI ≠ 全部桌面体验**：进系统桌面后，还需按 [post_install/README_POSTINSTALL.md](post_install/README_POSTINSTALL.md) 部署 `NativeAdrenoMetalV2.bundle`、关机卸载守护、音频 HAL 与菜单栏控制工具，才能获得完整硬件加速、四扬声器主动分频与 1 秒干净关机体验。

---

## 目录

1. [目标机硬件规格](#一-目标机硬件规格)
2. [已实现功能与硬件工作状态总表](#二-已实现功能与硬件工作状态总表)
3. [实机测试结果与多维度对比数据](#三-实机测试结果与多维度对比数据)
4. [仓库结构与核心引导配置说明](#四-仓库结构与核心引导配置说明)
5. [快速上手、双备份部署与救砖指南](#五-快速上手双备份部署与救砖指南)
6. [引用 PR、上游补丁与配套 APP 出处总表](#六-引用-pr上游补丁与配套-app-出处总表)
7. [开源致谢与许可证](#七-开源致谢与许可证)

---

## 一、 目标机硬件规格

| 硬件项目 | 实机规格 / 标识 | 备注 |
| :--- | :--- | :--- |
| **整机型号** | Lenovo Yoga Slim 7x Gen 9（`83ED`） | 仿白果机型 `Mac17,11`，BIOS 保持 `Flip to Boot = Disabled` |
| **系统版本** | `macOS 27.3`（`Build 26C60`，`Darwin 27.3.0 ARM64`） | 内核基于 Apple 开源 `xnu-12377.121.6`（`DEVELOPMENT_ARM64_BCM2837` 剥离 UBSan） |
| **处理器** | Qualcomm Snapdragon X Elite `X1E-78-100` | 12 核 Oryon（3 簇 4+4+4），全核 SMP、SCMI 按簇调频与 TSENS v2 温控 |
| **内存** | 32 GB LPDDR5X-8448 | 实测 CPU 内存带宽 `115 GB/s`，Wave 4B-2 Inner-Shareable 页表与内存优化 |
| **图形处理器** | Qualcomm Adreno X1-85（`chip-id 0x43050a01`） | NativeMetal V2 原生桌面合成、双 Ring 抢占、LLCC SCID=9、Wave 5B 全局 App 在途限流 |
| **内置显示屏** | 14.5 寸三星 3K OLED（`ATNA45DC02-0`，`2944×1840`） | 原生 `60 / 90 Hz`、9 档 HiDPI、10-bit / HDR XDR（最高 `993 nit` 可选入口）、自动亮度与原彩 |
| **无线网卡** | Qualcomm FastConnect 7800（`WCN7850`，PCIe 4） | Wi-Fi 7（WPA2/WPA3）、AWDL 隔空投送、MHI M3 休眠与 RDDM 故障自愈 |
| **蓝牙** | Qualcomm WCN7850 UART BT（SE6 `3.2 Mbps`） | 模拟 Apple `BCM_20702B0`，支持 HFP / A2DP / HID / LE / Wave 5B CVSD/SCO HCI 路由 |
| **音频** | LPASS ADSP + 4 路 WSA 功放 + 内置麦 | 配合 [`X1EAudio-MicNS`](https://github.com/iicto/X1EAudio-MicNS) 实现四扬声器 DSP V2.1 主动分频 + RNNoise AI 降噪麦 |
| **存储与接口** | PCIe Gen4 NVMe + 3× USB4 / USB-C（40 Gb/s + DP Alt Mode） | NVMe `PS4 (3mW) + ASPM L1SS`，USB-C 支持 4K120 外屏与 40 Gb/s 雷电外设 |
| **摄像头与 NPU** | OV02C10 前置摄像头 + Qualcomm Hexagon NPU（CDSP） | 支持 CMIO 虚拟相机取流（受物理开关控制）与 Hexagon NPU Metal/Vision 协同卸载 |

---

## 二、 已实现功能与硬件工作状态总表

| 模块 | 状态 | 实现程度与实机验收说明 |
| :--- | :---: | :--- |
| **Oryon 12 核 CPU 与调度** | ✅ | 全 12 核 SMP、`cpufreq=3` 按簇调频、`cpuidle=1` 硬件低功耗空闲、TSENS v2 温控、Wave 4B-2 补丁 `0034` Inner-Shareable 内存优化 |
| **Adreno X1-85 原生 GPU** | ✅ | NativeMetal V2 硬件桌面合成 + OpenCL 计算；含 Wave 3A–5A 无锁 Rust 后端、Mesa `ir3` 调度优化、D32S8 独立 S8 平面、Volatile 一致性回收，及 **Wave 5B 合成器优先 App 在途限流（`debug.x1e_gpu_app_inflight=2`，WindowServer 直通 Ring 0）** |
| **3K 90Hz OLED 与 HDR/XDR** | ✅ | 90 Hz 丝滑合成、自动亮度、原彩；`unixnu.toml` 提供 `macos`（标准高刷）与 `macos-hdr`（`993 nit` 原生 FP16 + eDP PQ HDR，源自 PR #116/#117）双入口 |
| **深度睡眠与极速唤醒（R4.1）** | ✅ | 原生零跳板 `pd_mode=4`（11 次核 `PSCI_CPU_OFF` + 主核 30s QTMR 切片 `PSCI_CPU_SUSPEND 0x4200c354`）+ `rpmh_mask=0x546` + 三星 OLED `EL_ON3/GPIO70` 冷断电 + ADSP Power-Limits/SMP2P；合盖开盖秒亮，0 重启 0 误醒 |
| **关机 / 重启防卡死（PR #29）** | ✅ | 修复 CDSP vnode `iocount` 泄漏 + XNU `0077`（`dk_shutdown_timeout_ms=6000`、`vfs_unmountall` 退避上限 `<=8s`、96B 阶段追踪、可撤防看门狗）+ 用户态 `com.x1e.shutdown-unmount` 1 秒内清理 FSKit/LIFS 挂载 |
| **Wi-Fi 7 与 AirDrop 隔空投送** | ✅ | WPA2/WPA3、菜单栏选网、开机自动连接、休眠 MHI M3 秒连、RDDM 崩溃退避自愈；与 Mac 双向隔空投送实测 `~50–54 MB/s` |
| **蓝牙与 SCO 语音（PR #32）** | ✅ | 键盘/鼠标/耳机立体声正常；Wave 5B 新增独立零栈帧 SCO 队列、`0x0428→0x043d` 扩展还原与 3.75 ms 节拍控制，实机 `sysctl -b debug.x1e_bt_stats` `sco:` 通道上线、`ovf=0 tx_to=0 faults=0` |
| **四扬声器与 AI 降噪麦克风** | ✅ | 原生 ADSP/AudioReach + 配套 [`X1EAudio-MicNS`](https://github.com/iicto/X1EAudio-MicNS) 四扬声器主动分频与 RNNoise AI 降噪麦，睡眠期全撤 13 路 PRM + 3 路 LDO |
| **键盘 / 触控板 / 触摸屏** | ✅ | 原生多指手势与 10 点触屏绑定内屏（基于 SnapI2CHID） |
| **NVMe SSD 与 APFS** | ✅ | 内置 SSD 原生读写，带 LBA 白名单写保护，睡眠期进入 `PS4 (3mW) + ASPM L1SS` |
| **USB 3 / 外接 4K120 / USB4** | ✅ | 三口正反盲插 5 Gb/s USB3；三口 USB-C DP 外屏最高 `3840×2400 @ 120Hz`（0 欠载）与一线通触控屏；`X1E_USB4=1` 可选启用三口 `40 Gb/s` 雷电 4 / ThunderboltIP |
| **4K 视频硬解硬编（VPU33）** | ✅ | H.264 / HEVC 硬编硬解，VP9 / AV1 硬解，支持动态 OPP 与 8-bit 零拷贝 SMMU |
| **电池 / EC 温控 / 限充** | ✅ | 完整电量/循环/健康度与原始 `mWh` 标尺（`debug.x1e_batt_raw`），配合 [`X1EControlBar`](https://github.com/iicto/Lenovo-Yoga-Slim-7x-X1EControlBar) 实现 PMIC 限充与 EC63 静音温控 |
| **OV02C10 前置摄像头** | ✅ | 配合 `X1E Camera Extension` 在 Photo Booth / FaceTime 正常取流，遵守物理隐私开关 |
| **Hexagon NPU（CDSP）** | 🔧 | 实况文本 `630 ms`、超分提速 `2.4x`、人脸追踪 `21.6 ms`；可选 `NM_V2_NPU_OFFLOAD=1` 协同提速 Metal |
| **iPhone 镜像 / 随航 / App Store iOS 应用** | ⏳ | 尚未打通（iOS 应用受 FairPlay `-42004` 限制，详见上游 [#19](https://github.com/sqlsec/Snapdragon-Hackintosh/issues/19)） |

---

## 三、 实机测试结果与多维度对比数据

> 以下数据全部在 **同一台 Lenovo Yoga Slim 7x Gen 9（83ED / X1E-78-100 / 32 GB LPDDR5X）** 实机采集，无估算注水。

### 3.1 同机跨系统基准性能对比（macOS 27.3 vs Windows 11 vs Linux）

| 测试项目 | macOS 27.3（本方案） | Windows 11（同机） | Linux（同机） | 对比结论 |
| :--- | ---: | ---: | ---: | :--- |
| **Geekbench 7.1 CPU 单核** | **2,219** | 2,119 | — | 领先 Win11 **+4.7%** |
| **Geekbench 7.1 CPU 多核** | **16,025** | 14,967 | 12,404 | 领先 Win11 **+7.1%** / Linux **+29.2%** |
| **Geekbench 7.1 GPU Metal（纯 GPU）** | **20,999** | — | — | 约为同机 Win11 GPU 得分 **1.3×** |
| **Geekbench 7.1 GPU Metal（NPU 协同）** | **22,418** | — | — | 开启 `NM_V2_NPU_OFFLOAD=1` 较基线 **+7.1% ~ +9.6%** |
| **Geekbench 7.1 GPU OpenCL** | **15,984** | 15,910 | — | **100.5%**（反超同机 Win11） |
| **CPU 内存带宽 / GPU 显存带宽** | **115 GB/s / 97 GB/s** | 115 GB/s | — | 与原厂 Win11 持平 |
| **90Hz 桌面毛玻璃拖窗帧率（Safari）** | **90.02 FPS** | — | — | `1% low = 87.58 FPS`，`0%` 帧超过 `16 ms` |

### 3.2 深度睡眠功耗演进对比（统一 `debug.x1e_batt_raw` 原始 `mWh` 标尺，离电合盖实测）

| 演进阶段 / 对照组 | 实测离电合盖功耗 | APSS 硬件断电占比 | 实机观测与说明 |
| :--- | ---: | ---: | :--- |
| 初始 S2Idle 基线 | `10 – 13 W` | `0%` | 机身明显发烫，醒后 Wi-Fi 偶发 `-108` 卡死 |
| 驱动电源树 + Retention | `7.57 W` | `0%` | 5.57 h 稳定不死机 |
| R0：`pd_mode=4` + `rpmh_mask=0x42`（4 h 复核） | `~3.93 W` | `>99%` | 首次实现 APSS 整簇硬件断电 |
| R1+R2：外设撤票（VPU/Audio/BT/GPU/ADSP PLD） | `3.47 W` | `99.6%` | `adsp_isl ~96.6%`（唤醒降至 `~10 Hz`） |
| **原厂 Ubuntu 6.17 `deep` 对照（同机）** | **`~3.05 W`** | `apss` 递增 | Gunyah EL1 架构下 `aosd/cxsd/ddr` 同样为 `0` |
| R3.4：OLED 冷断电 + `0x146`（8h24m 跨夜） | 毛 `1.28 W` / 纯 `~1.25 W` | `99.48%` | 连续 1,003 切片 0 重启 0 误醒，理论待机 ~56 h |
| R4.1：满血默认组合（68m20s 实测） | 毛 `1.36 W` / 纯 `~1.28–1.32 W` | `99.05%` | 连续 136 切片 0 报错，开盖 `120 ms` 秒亮 |
| **本版 Wave 5B（2026-12-28 实测 92m42s）** | **毛 `1.47 W` / 纯深睡估算 `~1.37 W`** | **`99.89%`** | `61,010 → 58,700 mWh`（净耗 `2,310 mWh` / 掉电 `3%`，含 ~99s 亮屏切网）；连续 **186 个 30s 切片** 0 重启 0 误醒，`adsp_isl 96.59%`（`10.00 Hz`），满电理论待机 **`48.6 – 52.1 h`**，**较原厂 Ubuntu 省电超 55%** |

> **功耗边界说明**：在当前 Gunyah EL2 之下的 EL1 架构中（与原厂 Ubuntu 6.17 相同），因保留 `MDSS_GDSC`（开盖 `120 ms` 秒亮免 DPU 冷重建）及 EL1/PCIe 屏障限制，AOP 侧 `aosd/cxsd/ddr` 仍为 `0`，`~1.25–1.37 W` 为当前稳定边界下的实测水平。

### 3.3 Wave 5B 核心专项与实机验收前后对比（2026-12-28 真机实测）

| 验收专项 | 优化前状态 | Wave 5B 实机实测结果 | 结论 |
| :--- | :--- | :--- | :---: |
| **内核编译与完整性检查** | — | `ZERO_FRAME_WARNINGS`、`0 UBSan`、`HOST_VM_INFO64=104`、22/22 特征串全绿、`verify_26c60.py` 全绿（108 fileset、94 Apple kext UUID 一致） | ✅ PASS |
| **GPU 合成器优先全局 App 限流** | 前景高负载 App 可挤占排队深度 | `debug.x1e_gpu_app_inflight=2`、`X1EGpuAppInflightCap=2`、`X1EGpuR1Peak=2`（并发压测严格钳位）；`Preempt trig=106 comp=106 nudge=0 tmo=0`、`Resets=0`、`IrqTimeouts=0` | ✅ PASS |
| **关机 / 重启防卡死（PR #29）** | 历史上累计产生 `20` 份 `.shutdownStall` 报告 | `com.x1e.shutdown-unmount` 1 秒内清理 FSKit 挂载；连续多次重启实测 **0 新增 `.shutdownStall`**，0 新增 panic | ✅ PASS |
| **蓝牙 CVSD/SCO HCI 路由（PR #32）** | 切蓝牙耳机语音输入易触发 GENI UART TX 超时断连 | `sysctl -b debug.x1e_bt_stats` 新增 `sco:` 遥测（`enh=2 mtu=240 cap=4`）；`uart ovf=0 tx_to=0`、`irq attached=1`、`h4 faults=0(crash=0)`，长睡唤醒后收发正常 | ✅ PASS |
| **NativeMetal V2 硬件回归（单跑 + 并发 + 深睡醒后）** | — | `w5a_regression` **4/4 PASS**（1501 draws `encode=1.19–1.39 ms`）、`w4b_regression` **3/3 PASS**（16/16 blend）、`p_fbf` **0/40 × 3**、`p_tg` **PASS (32 KiB)** | ✅ PASS |
| **定时 35s + 长时 93m 深度睡眠** | — | 两次深睡均 0 重启 0 报错；35s 定时唤醒 `apss=99.81%`，93m 离电合盖 `apss=99.89%`、`adsp_isl=96.59%`，醒后 Wi-Fi 跨网秒连且 `w5a_regression` 4/4 PASS | ✅ PASS |

### 3.4 核心外设与高速互连实测对比

| 测试场景 | 较早版本 / 基准 | 当前实测表现 | 提升幅度 |
| :--- | :--- | :--- | :--- |
| **隔空投送 AirDrop（Yoga → Mac）** | `135 MB / 89.8 s`（`1.5 MB/s`） | **`108.7 MB / 2.2 s`（`~50 MB/s`）** | 约 **33×** |
| **隔空投送 AirDrop（Mac → Yoga）** | `135 MB / 172.8 s`（`0.8 MB/s`） | **`108.7 MB / 2.0 s`（`~54 MB/s`）** | 约 **67×** |
| **外接 USB-C 显示器（左上口）** | `3840×2400 @ 60 Hz` | **`3840×2400 @ 120 Hz`（HBR3 4-lane，0 欠载）** | 刷新率 **2×** |
| **USB4 / 雷电 4 NVMe 硬盘盒（三口）** | — | **`40 Gb/s`（PCIe Gen3 x4），4 线程读 `2.62 GB/s`** | 全三口热插拔通过 |
| **ThunderboltIP 雷电网桥（直连 Mac）** | — | **单流 TCP `17.1 Gb/s` / 四流 60s `16.6 Gb/s`** | 万兆级直连 |

---

## 四、 仓库结构与核心引导配置说明

```text
Lenovo-Yoga-Slim-7x-83ED-X1E-macOS27-Hackintosh/
├── .gitignore                        # 严格拦截 machine.env、join.txt 及一切闭源大二进制
├── LICENSE                           # MIT 开源许可证（原创配置与脚本部分）
├── NOTICE                            # 第三方开源许可与无 Apple/Qualcomm 二进制声明
├── README.md                         # 本说明文档
├── config/
│   └── machine.env.example           # 纯净空占位身份与磁盘布局模板（严禁提交个人值）
├── EFI/
│   └── UniXNU/
│       ├── UniXNU.efi                # 实机验证版 UniXNU 引导器（SHA-256 已登记）
│       ├── unixnu.toml               # 实机 Wave 5B 满血菜单配置（含 macos / macos-hdr / macos-dp / macos-safe）
│       ├── Drivers/
│       │   └── DarwinBoot.efi        # ARM64 XNU 引导加载器
│       └── Payloads/
│           └── README.md             # 本地生成专属三码、ADT、KC 与脱敏固件包的完整指引
├── post_install/
│   ├── README_POSTINSTALL.md         # 系统侧加速插件、守护进程与配套 APP 安装总指南
│   ├── x1e-shutdown-unmount/         # PR #29 关机防卡死用户态 FSKit/LIFS 卸载守护
│   └── launchdaemons/                # clock-floor、smc-enable、display-ready、dp0 开源配置与脚本
└── tools/
    ├── gen-identity.py               # 独立生成全新随机三码（Serial/MLB/ECID/MAC）的脱敏工具
    ├── deploy_esp.sh                 # 双保险备份 + 6 项红线检查 + 清页缓存 SHA-256 校验安全部署脚本
    ├── rollback_esp.sh               # 一键从备份目录回滚至旧版可开机 EFI 的应急脚本
    ├── strip_gpuaddon_join.py        # 剥离 NGPUADD2 (.gpuaddon) 中明文 join.txt 的离线脱敏工具
    └── verify_macos_health.sh        # macOS 端 Wave 5B 真机健康度与遥测一键体检脚本
```

### `EFI/UniXNU/unixnu.toml` 实机启动菜单一览
- **`macos`（默认，2 秒自动进入）**：90 Hz 原生 Adreno Metal V2、Wi-Fi 7 + AWDL、蓝牙 + SCO、四扬声器 ADSP、OV02C10 摄像头、USB-C 全口、`x1e-sleep=1 x1e-gpu-slumber=1` 满血深度睡眠。
- **`macos-hdr`**：在 `macos` 基础上启用 `x1e-hdr=1`（原生 FP16 + eDP PQ `993 nit` OLED HDR/XDR，移除 `x1e-fb-bgra=1`）。
- **`macos-dp`**：启用 USB-C 外接显示（`x1e-dp-auto=3`、`x1e-ext=2`）及 5 分钟防黑屏看门狗（需先装 `x1e-dp0d` 与 `x1e-display-ready`）。
- **`macos-safe`**：应急安全模式（60 Hz CPU 渲染，无可选外设驱动，用于排障救砖）。

### 核心开源引导文件基准 SHA-256
```text
c362a180fb80bcfefc412a3e1ed5dbc566f85a18af5a2d24b6dee5f21301d434  EFI/UniXNU/UniXNU.efi
cd599bd192018ac254e6846e02bf57e9a1e3735f70866a2d113e3bfb17f064fb  EFI/UniXNU/Drivers/DarwinBoot.efi
0225ebbcc5ad2ef5f07cc5f3f66df30b6e6a5a359eb9a4b20efe9b4d3062a9a7  EFI/UniXNU/unixnu.toml
```

---

## 五、 快速上手、双备份部署与救砖指南

### 1. 生成本机唯一三码并编译专属 Payloads
详细步骤见 [EFI/UniXNU/Payloads/README.md](EFI/UniXNU/Payloads/README.md)：
```bash
# 1) 先克隆本机优化源码主仓（Ubuntu ARM64 宿主环境）
git clone -b unified-20261226 https://github.com/iicto/Snapdragon-Hackintosh.git
cd Snapdragon-Hackintosh

# 2) 生成完全属于你本机的全新三码与磁盘布局（严禁复用他人 machine.env）
python3 tools/gen-identity.py
sudo python3 tools/detect-disk-layout.py /dev/nvme0n1 --write

# 3) 按官方教程编译 26C60 内核集合（KC）、ADT 与本地固件 addon
export X1E_KC_PROFILE=26C60
bash tools/stage1-kc/build-kc-x1e.sh
```
> 若你在本地打包 `kc-x1e.macho.gpuaddon` 时曾加入过 `join.txt`，留档或移交前务必用本仓库提供的 `python3 tools/strip_gpuaddon_join.py` 剥离明文 Wi-Fi 密码。

### 2. 双备份安全部署到 ESP（Ubuntu 端）
```bash
# 仅同步更新本仓库的 UniXNU 引导器与 Wave 5B unixnu.toml（自动双备份 + 清页缓存 SHA-256 校验）：
sudo bash tools/deploy_esp.sh

# 若同时部署你本地刚编译好的 Payloads（kc-x1e.macho / .adt / .gpuaddon / .trustcache）：
sudo PAYLOAD_DIR=/path/to/Snapdragon-Hackintosh/build/xnu-x1e/26C60/efi bash tools/deploy_esp.sh
```

### 3. 进 macOS 后一键体检与救砖回滚
- **真机一键体检**（核对新内核 UUID、GPU 限流、蓝牙 SCO、深度睡眠与 `.shutdownStall` 计数）：
  ```bash
  bash tools/verify_macos_health.sh
  ```
- **应急回滚救砖**：若启动异常，切回 Ubuntu 后一条命令无损还原至部署前快照：
  ```bash
  sudo bash tools/rollback_esp.sh
  ```
- **睡眠在线热降级（免重启）**：若需临时关闭深度断电排障，在 macOS 终端执行：
  ```bash
  sysctl -w debug.x1e_sleep_rpmh_mask=0 debug.x1e_sleep_pd_mode=0 debug.x1e_edp_pwr_sleep=0
  ```

---

## 六、 引用 PR、上游补丁与配套 APP 出处总表

本项目的所有底层能力均站在社区众多优秀开发者的肩膀上，以下逐项标注精确出处与仓库链接：

### 6.1 核心上游基座与源码仓库
| 组件 / 方向 | 出处仓库 | 说明与许可证 |
| :--- | :--- | :--- |
| **Yoga Slim 7x 原生 macOS 主线** | [`sqlsec/Snapdragon-Hackintosh`](https://github.com/sqlsec/Snapdragon-Hackintosh) | Yoga Slim 7x 83ED 引导链、XNU 补丁与全套原生 kext 上游主仓（MIT + NOTICE） |
| **本机 Wave 1–5B & 深度睡眠优化源码仓** | [`iicto/Snapdragon-Hackintosh`](https://github.com/iicto/Snapdragon-Hackintosh)（`unified-20261226`） | 合入 Wave 1–5B 专项优化、深度睡眠 R1–R4.1 与 `0077` 26C60 上下文对齐的编译源码仓 |
| **骁龙 8 Elite 跨平台优化上游（Wave 5B 核心来源）** | [`mccding/Snapdragon8Elite-Hackintosh`](https://github.com/mccding/Snapdragon8Elite-Hackintosh) | Wave 5B 三大专项（GPU 合成器优先限流、PR #29 关机防卡死、PR #32 蓝牙 SCO HCI 路由）的上游原创与验证仓库 |
| **UEFI 引导与图形/Wi-Fi 框架** | [`UniXNU/UniXNU`](https://github.com/UniXNU/UniXNU) (`60f7305`)、[`UniXNU/DarwinBoot`](https://github.com/UniXNU/DarwinBoot) (`5243c68`)、[`UniXNU/NativeMetal`](https://github.com/UniXNU/NativeMetal) (`f884d7e`)、[`UniXNU/Ath12kWifi`](https://github.com/UniXNU/Ath12kWifi) (`61c3fac`) | ARM64 引导器、NativeMetal V2 图形后端（MIT / BSD-2-Clause-Patent）与 Wi-Fi 驱动框架（GPL-2.0） |
| **I2C-HID 输入框架** | [`Snapintosh/SnapI2CHID`](https://github.com/Snapintosh/SnapI2CHID) | 键盘、多指触控板与触屏原生驱动底座（MIT） |
| **k27 内核工具链与裸机移植** | [`Droid-VM/macOS-DroidVM`](https://github.com/Droid-VM/macOS-DroidVM)、[`AFK-surf/xnulinux`](https://github.com/AFK-surf/xnulinux)、[`lenzhang/UniXNU-xiaomipad8pro`](https://github.com/lenzhang/UniXNU-xiaomipad8pro) (`223b22c`)、[`yzddmr6`](https://github.com/yzddmr6) (`apfsprogs` / `onepluspad-2pro-macos`) | XNU 12377.121.6 交叉构建链、KC 组装、xHCI ABI 数据、APFS 工具与高通 ARM64 移植参考实现 |
| **Adreno `ir3` 着色器编译器与 XNU 内核** | [`Mesa`](https://gitlab.freedesktop.org/mesa/mesa)（`85fda3b` + GuangYiDing `loop-fmad`）、[`apple-oss-distributions/xnu`](https://github.com/apple-oss-distributions/xnu) | 着色器编译后端（MIT）与 Apple 开源 XNU 内核（APSL-2.0） |

### 6.2 引用的关键上游 PR 与专项 Commit 出处
| 专项 / PR 编号 | 精确出处链接 | 引入的核心功能与修复 |
| :--- | :--- | :--- |
| **GPU 合成器优先全局 App 限流** | [`mccding/Snapdragon8Elite-Hackintosh@90f48db`](https://github.com/mccding/Snapdragon8Elite-Hackintosh/commit/90f48db6f66eb3164d72af6eb9558803cc40828f) | 移植并适配至 X1E `X1EGpuAppPacing.h` / `X1EAdrenoCp`，默认 `debug.x1e_gpu_app_inflight=2`，WindowServer 豁免直通 Ring 0 |
| **PR #29（26C60 关机/重启防卡死四件套）** | [`mccding/Snapdragon8Elite-Hackintosh#29`](https://github.com/mccding/Snapdragon8Elite-Hackintosh/pull/29) | 移植适配至 X1E：`X1EAdspFw` 修复 CDSP vnode `iocount` 泄漏 + XNU 补丁 `0077`（`dk_shutdown_timeout_ms=6000`、`vfs_unmountall` 退避 `<=8s`、阶段追踪与可撤防看门狗）+ 用户态 `com.x1e.shutdown-unmount` 守护 |
| **PR #32（蓝牙 CVSD/SCO 走 HCI 路由）** | [`mccding/Snapdragon8Elite-Hackintosh#32`](https://github.com/mccding/Snapdragon8Elite-Hackintosh/pull/32) | 移植适配至 X1E：`X1EGeniUart` 超时快照 + `X1EBtH4` / `X1EBluetooth` 独立零栈帧 SCO 队列、`0x0428→0x043d` 扩展还原与 3.75 ms 节拍控制 |
| **PR #116 / #117（原生 993 nit OLED HDR/XDR）** | [`sqlsec/Snapdragon-Hackintosh`](https://github.com/sqlsec/Snapdragon-Hackintosh) | DPU 9.2 零拷贝 FP16 扫描输出 + 三星 OLED eDP PQ HDR/XDR 管线（`macos-hdr` 入口） |
| **社区修复合集（`#10`, `#21–#25`, `#27–#30`, `#34–#35`, `#44–#46`, `#59`, `#65`）** | [`sqlsec/Snapdragon-Hackintosh/pulls`](https://github.com/sqlsec/Snapdragon-Hackintosh/pulls)（例：[#59](https://github.com/sqlsec/Snapdragon-Hackintosh/pull/59)、[#65](https://github.com/sqlsec/Snapdragon-Hackintosh/pull/65)） | Photos XR / Color LCD 缩略图修复、SMMU GR0 偏移修正、`mockfs` 类型号修复、ELAN 触控板支持、USB4/雷电 4 与紧凑菜单栏社区验证 |
| **NativeMetal V2 & Mesa `ir3`（Wave 3A–5A）** | [`UniXNU/NativeMetal`](https://github.com/UniXNU/NativeMetal)（`80620fe`、`42dc219`、`f110aaa`、`b70652b`、`2c77683`、`5a3b1bf`、`98df874`、`6001811`）+ [`Mesa`](https://gitlab.freedesktop.org/mesa/mesa) `85fda3b` | 无锁 Rust 后端、Volatile BO 回收、WG256 计算着色器重编、RenderBox `_RB4` 双向写回、D32S8 S8 平面视图重靶向与 `ir3` 稀疏 liveness 调度 |

### 6.3 实机配套开源 APP 与系统扩展出处
| APP / 系统扩展 | 精确出处仓库 | 功能说明 |
| :--- | :--- | :--- |
| **`X1EControlBar.app`** | [`iicto/Lenovo-Yoga-Slim-7x-X1EControlBar`](https://github.com/iicto/Lenovo-Yoga-Slim-7x-X1EControlBar) | 原生 macOS 菜单栏控制中心：PMIC 限充、EC63 静音温控、PLD 硬件分路功耗曲线、四扬声器音效工坊与降噪麦控制 |
| **`X1EAudio.driver`（CoreAudio HAL）** | [`iicto/X1EAudio-MicNS`](https://github.com/iicto/X1EAudio-MicNS) | 四扬声器 DSP V2.1 主动分频 + RNNoise AI 降噪麦（0.15s 免密热调） |
| **`NativeAdrenoMetalV2.bundle`** | [`UniXNU/NativeMetal`](https://github.com/UniXNU/NativeMetal) + [`sqlsec/Snapdragon-Hackintosh`](https://github.com/sqlsec/Snapdragon-Hackintosh)（`tools/stage4-native-metal/`） | Adreno X1-85 原生 Metal 桌面加速与图形渲染插件 |
| **`X1E Camera.app` & `X1E Camera Extension.app`** | [`sqlsec/Snapdragon-Hackintosh`](https://github.com/sqlsec/Snapdragon-Hackintosh)（`tools/stage5-camera/`） | OV02C10 前置摄像头查看器与 macOS CMIO 虚拟相机扩展 |
| **`X1ERoundedCorners.app` / 灵动岛 / 紧凑菜单栏** | [`sqlsec/Snapdragon-Hackintosh`](https://github.com/sqlsec/Snapdragon-Hackintosh)（`tools/macos/rounded-corners/`、`dynamic_island.py`、`compact_menubar.py`） | 内置 3K OLED 屏幕圆角覆盖、按需灵动岛与 35 pt 矮菜单栏美化（可选） |

---

## 七、 开源致谢与许可证

- **社区致谢**：诚挚感谢 [`sqlsec`](https://github.com/sqlsec)、[`mccding`](https://github.com/mccding)、[`UniXNU`](https://github.com/UniXNU)、[`Snapintosh`](https://github.com/Snapintosh)、[`Droid-VM`](https://github.com/Droid-VM)、[`AFK-surf`](https://github.com/AFK-surf)、[`lenzhang`](https://github.com/lenzhang)、[`yzddmr6`](https://github.com/yzddmr6)、[`CyberK1911`](https://github.com/CyberK1911)、`GuangYiDing` 以及 `Mesa` 与 `XNU` 开源社区的持续贡献。
- **许可证**：本仓库原创文档与运维脚本以 [MIT License](LICENSE) 发布；引用的第三方组件与二进制遵循各自原许可证，详见 [NOTICE](NOTICE)。**本仓库不包含亦不分发任何 Apple、Qualcomm 或 Lenovo 专有系统文件与固件。**
