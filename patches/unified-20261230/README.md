# `unified-20261230` 补丁集（2026-12-31 ~ 2027-01-01，15 个提交）

本目录收录了基于 [`iicto/Snapdragon-Hackintosh`](https://github.com/iicto/Snapdragon-Hackintosh/tree/unified-20261230) `unified-20261230` 分支 **`bf97b14..650d955`** 导出的完整 Git 补丁集，涵盖 GPU 电源/内存滞回修复、5 个上游 Metal PR 语义合入、`rwlock_count=1` 启动 panic 热修复、按内容重算 `com.x1e.*` `LC_UUID` 的 `os_log` 解码修复、睡眠/NVMe/MEMLAT 加固，以及 `2027-01-01` `NativeAdrenoMetalV2.bundle` 增量迁入与测试适配。

---

## 补丁清单与详细来源

| 序号 | 补丁文件 | Commit | 来源与作用说明 |
| :---: | :--- | :---: | :--- |
| 0001 | `0001-fix-gpu-pm-memlat-Slumber-238-233-241-MEMLAT.patch` | [`bf97b14`](https://github.com/iicto/Snapdragon-Hackintosh/commit/bf97b14) | 修复 GPU Slumber 滞回，补合 [`sqlsec/Snapdragon-Hackintosh`](https://github.com/sqlsec/Snapdragon-Hackintosh/pulls) `#238`/`#233`/`#241` 保护逻辑，并接通 MEMLAT DDR/LLCC 自动调档 |
| 0002 | `0002-merge-metal-PR-239-swizzle-acosh-short-loops-ASTC-mi.patch` | [`5f16a4a`](https://github.com/iicto/Snapdragon-Hackintosh/commit/5f16a4a) | 语义三路合入上游 PR `#239`：深度 swizzle、`acosh`、short-loops、ASTC 与 mip 边界安全修复（跳过已剥离的 memoryless 补丁） |
| 0003 | `0003-merge-metal-PR-240-O-1-IOSurface-BO_IMPORT-OOM-222-2.patch` | [`88b88f4`](https://github.com/iicto/Snapdragon-Hackintosh/commit/88b88f4) | 语义合入上游 PR `#240`：O(1) IOSurface 索引、BO_IMPORT OOM 回收与 `#222`/`#203` 修复 |
| 0004 | `0004-merge-metal-PR-227-PM4-Mode-9-FB-fetch-VFS.patch` | [`6f0fa01`](https://github.com/iicto/Snapdragon-Hackintosh/commit/6f0fa01) | 语义合入上游 PR `#227`：PM4 Mode 9 尾同步、FB-fetch 屏障与去除 VFS 轮询（叠加本地 A6 `CP_WAIT_FOR_ME`） |
| 0005 | `0005-merge-metal-PR-228-MetalPack-Tier-D-RO-air-v3-RAM-LR.patch` | [`93c0010`](https://github.com/iicto/Snapdragon-Hackintosh/commit/93c0010) | 语义合入上游 PR `#228`：沙盒 MetalPack Tier D、RO `air-v3` 回退与 RAM 着色器 LRU |
| 0006 | `0006-merge-metal-PR-229-UBWC-4.0-BGA.patch` | [`ef4b74a`](https://github.com/iicto/Snapdragon-Hackintosh/commit/ef4b74a) | 语义合入上游 PR `#229`：动态 UBWC 4.0 扫描输出与 `&BGA`，清理废弃的 `patch-scanout-ubwc.py` |
| 0007 | `0007-fix-gpu-clientMemoryForType-IORWLockRead-fGate-rwloc.patch` | [`4161c8d`](https://github.com/iicto/Snapdragon-Hackintosh/commit/4161c8d) | **原创热修复**：移除 `X1EAdrenoService.cpp` `clientMemoryForType()` 合并 `#238` 后残留的重复第 2 次 `IORWLockRead(fGate)`，根治 `rwlock_count=1` 启动 panic |
| 0008 | `0008-stage1-kc-com.x1e.-kext-LC_UUID-os_log.patch` | [`850f92c`](https://github.com/iicto/Snapdragon-Hackintosh/commit/850f92c) | **原创修复**：新增 `tools/stage1-kc/kc_rehash_x1e_uuids.py`（已同步至本仓库 `tools/`），按内容重算 `com.x1e.*` `LC_UUID` 并接入 `build-kc-x1e.sh`，防止 macOS `logd` 复用 `/var/db/uuidtext/` 旧缓存 |
| 0009 | `0009-stage1-kc-LC_UUID-16-KC.patch` | [`411b636`](https://github.com/iicto/Snapdragon-Hackintosh/commit/411b636) | **原创幂等修复**：哈希计算时对 `LC_UUID` 自身 16 字节清零掩码，解决真机 `MH_FILESET` `__TEXT` 覆盖 Mach-O header 导致的二次运行 UUID 漂移问题 |
| 0010 | `0010-fix-usb-nvme-display-gpu-NVMe-swap_wait-GPU.patch` | [`1393798`](https://github.com/iicto/Snapdragon-Hackintosh/commit/1393798) | 修复睡眠唤醒时序死循环、NVMe 低功耗跳步、`swap_wait` 误报及 GPU 轻载高频驻留 |
| 0011 | `0011-fix-sleep-gX1EBoardGdscMode-3-2-USB-GDSC-halting-5s.patch` | [`0611292`](https://github.com/iicto/Snapdragon-Hackintosh/commit/0611292) | 将 `gX1EBoardGdscMode` 默认由 `3` 改为 `2`，避免提前断电 USB GDSC 引发 halting 超时与 5s 死循环 |
| 0012 | `0012-feat-memlat-debug.x1e_memlat_floor-1-x1e-memlat-floo.patch` | [`3bb27f3`](https://github.com/iicto/Snapdragon-Hackintosh/commit/3bb27f3) | 默认开启 `debug.x1e_memlat_floor=1`，保留 `x1e-memlat-floor=0` 回退 |
| 0013 | `0013-fix-metal-stage4.patch` | [`95120ec`](https://github.com/iicto/Snapdragon-Hackintosh/commit/95120ec) | 修复 `stage4` 准备脚本与补丁锚点冲突，打通端到端构建 |
| 0014 | `0014-feat-metal-512c5d5-5f16a4a-prepare-.py.patch` | [`8f1d883`](https://github.com/iicto/Snapdragon-Hackintosh/commit/8f1d883) | 保持 `NativeMetal-x185.sha256`（34/34 基线）不变，将 `512c5d5`（PR `#182`/`#183`）与 `5f16a4a`（PR `#239`）增量迁入 `prepare-*.py` 并修复 3 处锚点冲突 |
| 0015 | `0015-test-metal-test_own550_fp16-test_4ac64ecb-test_iosur.patch` | [`650d955`](https://github.com/iicto/Snapdragon-Hackintosh/commit/650d955) | 适配 `test_own550_fp16.py`、`test_4ac64ecb_correctness_hardening.py` 与 `test_iosurface_index_and_pr222_203.py` 测试桩及 `x185` 锚点 |

---

## 应用方式

在 `Snapdragon-Hackintosh` 源码仓库（基于 `bf97b14^`）中按序应用：

```bash
git am /path/to/Lenovo-Yoga-Slim-7x-83ED-X1E-macOS27-Hackintosh/patches/unified-20261230/*.patch
```

或直接拉取已合入的分支：

```bash
git clone -b unified-20261230 https://github.com/iicto/Snapdragon-Hackintosh.git
```

---

## 真机验收结果（Yoga Slim 7x 83ED · macOS `27.3.0 / 26C60`）

- 现役部署 `kc-x1e.macho` SHA-256：`3ec67acbd5e0cc82d45ff4b7323ce310958747b056fb40fc399440667015d3e4`
- `<compose failure [UUID]>`：`427 → 0`
- `decode: mismatch`：`839 → 0`
- 新增 `.ips` 崩溃报告：`0`
- GPU Slumber：`entries=9 wakes=8 warm=8 cold=0 fail=0 max_wake_us=6313`
- MEMLAT：`run=1 cfg=1 tx=70 fail=0/0`
- TSENS：`max=55.6C thr=0 valid=1`
- ADSP：`st=12 run=0 err=0 class=OK readyMs=242 ssrAcks=1`

### `2027-01-01` `NativeAdrenoMetalV2.bundle` 真机回归（`8f1d883` + `650d955`）
- 现役 Bundle SHA-256：`b85210d8e02c038eddac06500a8c1e0b724b4844c18af7cc376086f487996ba5`（`15777888` 字节 / `arm64e`，inode `8735056`）
- 桌面 `WindowServer`：经 `sudo launchctl kickstart -k system/com.apple.WindowServer` 重启为 PID `3529`，`lsof` 确认映射新 inode `8735056`
- 主机回归：`test_pm4_submit_end_sync`（`-DX1E_PM4_TEST=1`）`20/20 PASS`、`test_own550_fp16.py` `PASS`、`test_4ac64ecb_correctness_hardening.py`（`X1E_DISABLE_SANITIZERS=1`）`00/01/02/03/05/06 PASS`（`04_pr135` `[SKIP]`）
- 真机探针：`resource_completion` / `buffer_texture_rows` / `depth_reuse` / `depth_mips_shader_read` / `short_loops` / `math_intrinsics` / `astc_textures` / `metal_caps_probe` **8/8 全部 PASS**
