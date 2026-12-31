# EFI/UniXNU/Payloads 构建与脱敏指引

为了同时满足 **隐私零泄露** 与 **开源合规**，本目录**故意不包含**以下 4 个文件（已在 `.gitignore` 中硬拦截）：

| 文件名 | 大小 | 未随公开仓库分发的原因 | 获取方式 |
| :--- | ---: | :--- | :--- |
| `kc-x1e.macho` | ~86 MiB | 内含 94 个 Apple 原生闭源 kext 与你本机的磁盘 LBA/UUID 安全边界 | 在本机 Linux 构建环境从 [`iicto/Snapdragon-Hackintosh`](https://github.com/iicto/Snapdragon-Hackintosh) 编译生成 |
| `kc-x1e.macho.adt` | ~21 KiB | 内含你本机的 **SMBIOS 三码（`X1E_SERIAL` / `X1E_MLB` / `X1E_ECID`）、Wi-Fi/BT MAC 前缀及 APFS Root/Preboot UUID** | 运行 `tools/gen-identity.py` 生成全新个人三码后由 `build-kc-x1e.sh` 自动生成 |
| `kc-x1e.macho.trustcache` | ~441 KiB | Apple IPSW 提取的系统信任缓存（CDHash 表） | 从你自己下载的 macOS 27.3 (`26C60`) IPSW 本地提取 |
| `kc-x1e.macho.gpuaddon` | ~9.0 MiB | 内含 Qualcomm WCN7850 专有 Wi-Fi/蓝牙固件，且构建时若勾选 `--join` 会嵌入明文 Wi-Fi 密码 `join.txt` | 从 Ubuntu `/lib/firmware` 本地打包；留档前可用 `tools/strip_gpuaddon_join.py` 剥离明文 `join.txt` |

---

## 本机复现 `unified-20261230` `26C60` Payloads 完整步骤（Ubuntu ARM64）

1. **拉取最新统一源码分支（含 Wave 5B、深度睡眠 R4.1、USB 10 Gbps / USB4、GPU Slumber 滞回、MEMLAT 自动调档与 `memlat_floor` 默认开启、睡眠/USB GDSC 与 NVMe/GPU 加固、上游 Metal PR `#227–#229/#239–#240`、`4161c8d` panic 热修复、`850f92c`/`411b636` `LC_UUID` 按内容重算及 `8f1d883`/`650d955` Metal Bundle 增量与测试适配）**：
   ```bash
   git clone -b unified-20261230 https://github.com/iicto/Snapdragon-Hackintosh.git
   cd Snapdragon-Hackintosh
   ```
2. **生成你自己的唯一三码与本机磁盘布局**（切勿复用他人 `config/machine.env`）：
   ```bash
   python3 tools/gen-identity.py
   sudo python3 tools/detect-disk-layout.py /dev/nvme0n1 --write
   # 再按 docs/zh-CN/install.md 填入你本机的 X1E_ROOT_UUID 与 X1E_BOOT_UUID
   ```
3. **执行 26C60 全量构建与自动化验真**（113 fileset、98 Apple kext UUID 全匹配）：
   ```bash
   export DVM_DIR=~/Documents/Github/xnulinux-dvm
   export X1E_KC_PROFILE=26C60
   export X1E_CAMERA_LINUX=~/x1e-camera-linux
   export X1E_USB4=1
   export X1E_FRAME_WARN=16384
   bash tools/stage1-kernel/prepare-tree.sh
   bash tools/stage1-kernel/build-xnu-x1e.sh
   bash tools/stage1-kc/build-kc-x1e.sh
   python3 tools/stage1-kc/verify_26c60.py \
     build/xnu-x1e/26C60/efi/kc-x1e.macho \
     --apple-kc build/26C60/kc-26C60-vma2.bin \
     --usb-ir0-abi tools/stage1-kc/native-usb/abi-26C60-vma2.json
   ```
4. **（可选）剥离 `gpuaddon` 中的明文 Wi-Fi 凭证**：
   ```bash
   python3 /path/to/Lenovo-Yoga-Slim-7x-83ED-X1E-macOS27-Hackintosh/tools/strip_gpuaddon_join.py \
     build/xnu-x1e/26C60/efi/kc-x1e.macho.gpuaddon \
     build/xnu-x1e/26C60/efi/kc-x1e.macho.gpuaddon.clean
   ```
5. **双备份部署至 ESP**：
   ```bash
   sudo PAYLOAD_DIR="$(pwd)/build/xnu-x1e/26C60/efi" \
     bash /path/to/Lenovo-Yoga-Slim-7x-83ED-X1E-macOS27-Hackintosh/tools/deploy_esp.sh
   ```
   > **现役验收基线（2026-12-31）**：`build-kc-x1e.sh` 末尾已自动调用 `tools/kc_rehash_x1e_uuids.py` 为 13 个 `com.x1e.*` 成员生成确定性内容哈希 `LC_UUID`（绝不触碰 `com.apple.*`），避免 macOS `logd` 复用 `/var/db/uuidtext/` 旧缓存导致解码失配（`<compose failure [UUID]>` `427 → 0`、`decode: mismatch` `839 → 0`）。当前本机现役 `kc-x1e.macho` SHA-256：`3ec67acbd5e0cc82d45ff4b7323ce310958747b056fb40fc399440667015d3e4`。
