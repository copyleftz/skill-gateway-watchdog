#!/bin/bash
# Gateway Watchdog 安装脚本

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OPENCLAW_DIR="${HOME}/.openclaw"
SCRIPTS_DIR="${OPENCLAW_DIR}/scripts"
LAUNCHD_DIR="${HOME}/Library/LaunchAgents"

echo "🔧 Installing Gateway Watchdog..."

# 创建目录
mkdir -p "${SCRIPTS_DIR}"
mkdir -p "${OPENCLAW_DIR}/logs"
mkdir -p "${LAUNCHD_DIR}"

# 复制脚本
cp "${SCRIPT_DIR}/scripts/gateway-watchdog.sh" "${SCRIPTS_DIR}/"
cp "${SCRIPT_DIR}/scripts/watchdog-ctl.sh" "${SCRIPTS_DIR}/"
cp "${SCRIPT_DIR}/scripts/openclaw-wrapper" "${SCRIPTS_DIR}/" 2>/dev/null || true

# 设置权限
chmod +x "${SCRIPTS_DIR}/gateway-watchdog.sh"
chmod +x "${SCRIPTS_DIR}/watchdog-ctl.sh"

# 复制 LaunchAgent plist
cp "${SCRIPT_DIR}/scripts/com.openclaw.gateway-watchdog.plist" "${LAUNCHD_DIR}/"

# 加载服务
launchctl load "${LAUNCHD_DIR}/com.openclaw.gateway-watchdog.plist" 2>/dev/null || true

echo ""
echo "✅ Installation complete!"
echo ""
echo "Control commands:"
echo "  ${SCRIPTS_DIR}/watchdog-ctl.sh status  # 查看状态"
echo "  ${SCRIPTS_DIR}/watchdog-ctl.sh logs    # 查看日志"
echo ""
echo "Logs: ${OPENCLAW_DIR}/logs/gateway-watchdog.log"
