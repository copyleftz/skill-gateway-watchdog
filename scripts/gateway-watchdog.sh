#!/bin/bash
# Gateway Watchdog 核心脚本
# 自动检测并重启 OpenClaw Gateway

# 强制使用正确的 Node.js 版本
export PATH="/Users/zy/.local/node/bin:${HOME}/.local/node/bin:${PATH}"

LOG_FILE="${HOME}/.openclaw/logs/gateway-watchdog.log"
PID_FILE="${HOME}/.openclaw/gateway-watchdog.pid"
CHECK_INTERVAL=30

# 确保日志目录存在
mkdir -p "$(dirname "$LOG_FILE")"

# 检查是否已经在运行
if [ -f "$PID_FILE" ]; then
    OLD_PID=$(cat "$PID_FILE" 2>/dev/null)
    if ps -p "$OLD_PID" > /dev/null 2>&1; then
        echo "[$(date '+%Y-%m-%d %H:%M:%S')] Watchdog already running (PID: $OLD_PID)" >> "$LOG_FILE"
        exit 0
    fi
fi
echo $$ > "$PID_FILE"

# 日志函数
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" >> "$LOG_FILE"
}

log "===== Gateway Watchdog Started ====="
log "Using Node.js: $(which node 2>/dev/null || echo 'not found') ($(node --version 2>/dev/null || echo 'unknown'))"
log "Check interval: ${CHECK_INTERVAL}s"

# 主循环
while true; do
    # 检查 gateway 是否运行（通过 HTTP 端口检测）
    if ! curl -s http://127.0.0.1:18789/ >/dev/null 2>&1; then
        log "⚠️ Gateway is DOWN! Attempting to restart..."
        
        # 尝试启动 gateway
        if openclaw gateway start >> "$LOG_FILE" 2>&1; then
            sleep 5
            if curl -s http://127.0.0.1:18789/ >/dev/null 2>&1; then
                log "✅ Gateway restarted successfully"
            else
                log "❌ Gateway start command executed but service not responding"
            fi
        else
            log "❌ Failed to start gateway"
        fi
    fi
    
    # 等待下次检查
    sleep "$CHECK_INTERVAL"
done
