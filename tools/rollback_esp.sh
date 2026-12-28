#!/usr/bin/env bash
# Lenovo Yoga Slim 7x (83ED / X1E) 一键回滚至最近一次可开机 ESP 备份脚本
set -euo pipefail

BAK="${1:-/root/esp-backup-latest}"
ESP_DIR="${ESP_DIR:-/boot/efi/EFI/UniXNU}"
PAY="$ESP_DIR/Payloads"

if [ "$(id -u)" -ne 0 ]; then
  echo "请使用 sudo 运行本脚本: sudo bash $0 [备份目录]" >&2
  exit 1
fi
[ -d "$BAK" ] || { echo "[FAIL] 未找到备份目录: $BAK" >&2; exit 1; }

echo "==> 正在从 $BAK 回滚 ESP..."
for f in UniXNU.efi unixnu.toml; do
  [ -f "$BAK/$f" ] && cp -f --no-preserve=ownership,mode "$BAK/$f" "$ESP_DIR/$f"
done
[ -f "$BAK/Drivers/DarwinBoot.efi" ] && cp -f --no-preserve=ownership,mode "$BAK/Drivers/DarwinBoot.efi" "$ESP_DIR/Drivers/DarwinBoot.efi"
for f in kc-x1e.macho kc-x1e.macho.adt kc-x1e.macho.gpuaddon kc-x1e.macho.trustcache; do
  [ -f "$BAK/Payloads/$f" ] && cp -f --no-preserve=ownership,mode "$BAK/Payloads/$f" "$PAY/$f"
done

find "$ESP_DIR" -name "._*" -delete 2>/dev/null || true
sync
echo 3 > /proc/sys/vm/drop_caches

verify_pair() {
  local s1 s2
  s1="$(sha256sum "$1" | awk '{print $1}')"
  s2="$(sha256sum "$2" | awk '{print $1}')"
  echo "  restored $(basename "$2"): $s2"
  [ "$s1" = "$s2" ] || { echo "[FAIL] 回滚 SHA-256 校验失败: $2" >&2; exit 1; }
}
for f in UniXNU.efi unixnu.toml; do
  [ -f "$BAK/$f" ] && verify_pair "$BAK/$f" "$ESP_DIR/$f"
done
[ -f "$BAK/Drivers/DarwinBoot.efi" ] && verify_pair "$BAK/Drivers/DarwinBoot.efi" "$ESP_DIR/Drivers/DarwinBoot.efi"
for f in kc-x1e.macho kc-x1e.macho.adt kc-x1e.macho.gpuaddon kc-x1e.macho.trustcache; do
  [ -f "$BAK/Payloads/$f" ] && verify_pair "$BAK/Payloads/$f" "$PAY/$f"
done

echo "ESP_ROLLBACK_OK"
