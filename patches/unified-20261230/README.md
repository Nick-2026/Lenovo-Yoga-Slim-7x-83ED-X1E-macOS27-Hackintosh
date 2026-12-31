# `unified-20261230` 补丁集（2026-12-31，9 个提交）

本目录收录了基于 [`iicto/Snapdragon-Hackintosh`](https://github.com/iicto/Snapdragon-Hackintosh/tree/unified-20261230) `unified-20261230` 分支 **`bf97b14..411b636`** 导出的完整 Git 补丁集，涵盖 GPU 电源/内存滞回修复、5 个上游 Metal PR 语义合入、`rwlock_count=1` 启动 panic 热修复，以及按内容重算 `com.x1e.*` `LC_UUID` 的 `os_log` 解码修复。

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
