#!/usr/bin/env bash
# Lenovo Yoga Slim 7x (83ED / X1E) macOS 27.3 (26C60) Wave 5B 真机健康与遥测一键体检脚本
set -euo pipefail

echo "=== [1/6] 内核版本与启动基准 ==="
sysctl kern.uuid kern.boottime 2>/dev/null || true
uname -a

echo ""
echo "=== [2/6] GPU 合成器优先限流与 NativeAdrenoGpuPublished 遥测 ==="
sysctl debug.x1e_gpu_app_inflight debug.x1e_gpu_r1_depth 2>/dev/null || true
ioreg -r -c NativeAdrenoGpuPublished -d 1 | grep -E "X1EGpuAppInflightCap|X1EGpuR1Limit|X1EGpuR1Peak|X1EGpuPreempt|X1EGpuWaitHist|X1EGpuIrqTimeouts|X1EGpuResets|X1EGpuPoisoned|X1EGpuGxPowered" || true

echo ""
echo "=== [3/6] 蓝牙 UART / H4 / SCO 遥测（PR #32） ==="
sysctl -b debug.x1e_bt_stats 2>/dev/null | grep -E "^(mode=|uart:|irq:|h4:|sco:)" || true

echo ""
echo "=== [4/6] 深度睡眠与原始 mWh 电量标尺（R4.1） ==="
sysctl debug.x1e_sleep_max debug.x1e_sleep_pd_mode debug.x1e_sleep_rpmh_mask debug.x1e_batt_raw machdep.x1e_sleep machdep.x1e_soc_sleep_stats 2>/dev/null || true
pmset -g stats 2>/dev/null || true

echo ""
echo "=== [5/6] 关机卸载守护与热区温度（PR #29 + TSENS） ==="
launchctl print system/com.x1e.shutdown-unmount 2>/dev/null | grep -E "state =|pid =" || echo "com.x1e.shutdown-unmount: 未安装或未加载"
sysctl debug.x1e_tsens debug.x1e_ec_temp debug.x1e_ec_fan 2>/dev/null || true

echo ""
echo "=== [6/6] 诊断报告检查（.shutdownStall 计数） ==="
STALL_CNT="$(find /Library/Logs/DiagnosticReports -maxdepth 1 -name '*.shutdownStall' 2>/dev/null | wc -l | tr -d ' ')"
echo "DiagnosticReports .shutdownStall count: $STALL_CNT"
echo "HEALTH_CHECK_DONE"
