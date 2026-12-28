#!/usr/bin/env bash
# Lenovo Yoga Slim 7x (83ED / X1E) ESP 安全双备份与原子部署脚本（在 Linux/Ubuntu 下以 sudo 运行）
# 规范：
#   1. 双保险备份：完整备份至 /root/esp-backup-pre_deploy_<TS>/ + 轻量应急备份至 /boot/efi/OC_Backups/
#   2. 同级保留非冲突后缀应急副本（*.working_bak）
#   3. 校验 unixnu.toml 6 项红线，清理 ._* 残留，sync + 清页缓存后逐文件回读 SHA-256 校验
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
EFI_SRC="${EFI_SRC:-$REPO_ROOT/EFI/UniXNU}"
PAYLOAD_DIR="${PAYLOAD_DIR:-}"
ESP_DIR="${ESP_DIR:-/boot/efi/EFI/UniXNU}"
PAY="$ESP_DIR/Payloads"
TS="$(date +%Y%m%d_%H%M%S)"

if [ "$(id -u)" -ne 0 ]; then
  echo "请使用 sudo 运行本脚本: sudo PAYLOAD_DIR=/path/to/your/built/efi bash $0" >&2
  exit 1
fi

if [ ! -d "$ESP_DIR" ]; then
  echo "[FAIL] 未检测到挂载的 ESP 目录: $ESP_DIR" >&2
  exit 1
fi

echo "==> [1/5] 校验待部署 unixnu.toml 红线项"
TOML_SRC="$EFI_SRC/unixnu.toml"
for req in "-v" "vc-text=1" "x1e-typec-pan=3" "timeout = 2" 'id = "macos"' 'id = "macos-hdr"'; do
  grep -Fq -- "$req" "$TOML_SRC" || { echo "[FAIL] unixnu.toml 缺少红线项: $req" >&2; exit 1; }
done
echo "  [OK] unixnu.toml 6/6 红线全绿"

echo "==> [2/5] 执行双备份（/root 全量备份 + /boot/efi/OC_Backups 本盘独立目录）"
BAK_ROOT="/root/esp-backup-pre_deploy_$TS"
BAK_ESP="/boot/efi/OC_Backups/pre_deploy_$TS"
mkdir -p "$BAK_ROOT/Drivers" "$BAK_ROOT/Payloads" "$BAK_ESP"
[ -f "$ESP_DIR/UniXNU.efi" ] && cp -a "$ESP_DIR/UniXNU.efi" "$BAK_ROOT/"
[ -f "$ESP_DIR/unixnu.toml" ] && cp -a "$ESP_DIR/unixnu.toml" "$BAK_ROOT/"
[ -d "$ESP_DIR/Drivers" ] && cp -a "$ESP_DIR/Drivers/." "$BAK_ROOT/Drivers/"
[ -d "$PAY" ] && cp -a "$PAY/." "$BAK_ROOT/Payloads/"
(cd "$BAK_ROOT" && find . -type f ! -name "SHA256SUMS.txt" -print0 | xargs -0 sha256sum > SHA256SUMS.txt)
for f in UniXNU.efi unixnu.toml; do
  [ -f "$ESP_DIR/$f" ] && cp --no-preserve=ownership,mode "$ESP_DIR/$f" "$BAK_ESP/"
done
[ -f "$PAY/kc-x1e.macho.adt" ] && cp --no-preserve=ownership,mode "$PAY/kc-x1e.macho.adt" "$BAK_ESP/"
cp --no-preserve=ownership,mode "$BAK_ROOT/SHA256SUMS.txt" "$BAK_ESP/"
ln -sfn "$BAK_ROOT" /root/esp-backup-latest
echo "  [OK] 全量备份: $BAK_ROOT"
echo "  [OK] 本盘应急: $BAK_ESP"

echo "==> [3/5] 保留同级非冲突应急副本（*.working_bak）"
mkdir -p "$ESP_DIR/Drivers" "$PAY"
[ -f "$ESP_DIR/unixnu.toml" ] && cp -f --no-preserve=ownership,mode "$ESP_DIR/unixnu.toml" "$ESP_DIR/unixnu.toml.working_bak"
[ -f "$PAY/kc-x1e.macho.adt" ] && cp -f --no-preserve=ownership,mode "$PAY/kc-x1e.macho.adt" "$PAY/kc-x1e.macho.adt.working_bak"
[ -f "$PAY/kc-x1e.macho.gpuaddon" ] && cp -f --no-preserve=ownership,mode "$PAY/kc-x1e.macho.gpuaddon" "$PAY/kc-x1e.macho.gpuaddon.working_bak"

echo "==> [4/5] 干净写入引导器与配置（若指定 PAYLOAD_DIR 则同步写入本地自编 Payloads）"
cp -f --no-preserve=ownership,mode "$EFI_SRC/UniXNU.efi" "$ESP_DIR/UniXNU.efi"
cp -f --no-preserve=ownership,mode "$EFI_SRC/Drivers/DarwinBoot.efi" "$ESP_DIR/Drivers/DarwinBoot.efi"
cp -f --no-preserve=ownership,mode "$TOML_SRC" "$ESP_DIR/unixnu.toml"

DEPLOYED_PAY=()
if [ -n "$PAYLOAD_DIR" ]; then
  for f in kc-x1e.macho kc-x1e.macho.adt kc-x1e.macho.gpuaddon kc-x1e.macho.trustcache; do
    if [ -f "$PAYLOAD_DIR/$f" ]; then
      cp -f --no-preserve=ownership,mode "$PAYLOAD_DIR/$f" "$PAY/$f"
      DEPLOYED_PAY+=("$f")
    fi
  done
fi

find "$ESP_DIR" "$BAK_ESP" -name "._*" -delete 2>/dev/null || true
sync
echo 3 > /proc/sys/vm/drop_caches

echo "==> [5/5] 清页缓存回读逐文件 SHA-256 校验"
verify_pair() {
  local s1 s2
  s1="$(sha256sum "$1" | awk '{print $1}')"
  s2="$(sha256sum "$2" | awk '{print $1}')"
  echo "  $(basename "$2"): $s2"
  [ "$s1" = "$s2" ] || { echo "[FAIL] SHA-256 不一致: $2" >&2; exit 1; }
}
verify_pair "$EFI_SRC/UniXNU.efi" "$ESP_DIR/UniXNU.efi"
verify_pair "$EFI_SRC/Drivers/DarwinBoot.efi" "$ESP_DIR/Drivers/DarwinBoot.efi"
verify_pair "$TOML_SRC" "$ESP_DIR/unixnu.toml"
for f in "${DEPLOYED_PAY[@]}"; do
  verify_pair "$PAYLOAD_DIR/$f" "$PAY/$f"
done

df -h /boot/efi
echo "ESP_DEPLOY_AND_VERIFY_OK"
