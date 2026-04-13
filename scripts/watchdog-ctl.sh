#!/bin/bash
# Gateway Watchdog 控制脚本

PLIST_NAME="com.openclaw.gateway-watchdog"
PLIST_PATH="${HOME}/Library/LaunchAgents/${PLIST_NAME}.plist"
SCRIPT_PATH="${HOME}/.openclaw/scripts/gateway-watchdog.sh"
LOG_PATH="${HOME}/.openclaw/logs/gateway-watchdog.log"

show_help() {
    echo "Gateway Watchdog Controller"
    echo ""
    echo "Usage: $0 [command]"
    echo ""
    echo "Commands:"
    echo "  start       Start watchdog"
    echo "  stop        Stop watchdog"
    echo "  status      Show status"
    echo "  restart     Restart watchdog"
    echo "  logs        View logs"
    echo "  install     Install and start"
    echo "  uninstall   Uninstall watchdog"
    echo ""
}

start_watchdog() {
    echo "🚀 Starting Gateway Watchdog..."
    launchctl load "$PLIST_PATH" 2>/dev/null
    sleep 1
    if launchctl list | grep -q "$PLIST_NAME"; then
        echo "✅ Watchdog started"
    else
        echo "❌ Failed to start"
    fi
}

stop_watchdog() {
    echo "🛑 Stopping Gateway Watchdog..."
    launchctl unload "$PLIST_PATH" 2>/dev/null
    if [ -f "$HOME/.openclaw/gateway-watchdog.pid" ]; then
        kill "$(cat "$HOME/.openclaw/gateway-watchdog.pid")" 2>/dev/null || true
        rm -f "$HOME/.openclaw/gateway-watchdog.pid"
    fi
    echo "✅ Watchdog stopped"
}

status_watchdog() {
    echo "📊 Watchdog Status:"
    echo "-------------------"
    if launchctl list | grep -q "$PLIST_NAME"; then
        echo "🟢 Watchdog: Running"
    else
        echo "🔴 Watchdog: Stopped"
    fi
    
    echo ""
    echo "📊 Gateway Status:"
    if curl -s http://127.0.0.1:18789/ >/dev/null 2>&1; then
        echo "🟢 Gateway: Running (http://127.0.0.1:18789)"
    else
        echo "🔴 Gateway: Not responding"
    fi
    
    echo ""
    echo "📊 Recent Logs (last 5 lines):"
    if [ -f "$LOG_PATH" ]; then
        tail -n 5 "$LOG_PATH"
    else
        echo "No logs yet"
    fi
}

restart_watchdog() {
    stop_watchdog
    sleep 1
    start_watchdog
}

show_logs() {
    echo "📜 Watchdog Logs (Ctrl+C to exit):"
    if [ -f "$LOG_PATH" ]; then
        tail -f "$LOG_PATH"
    else
        echo "Log file not found: $LOG_PATH"
    fi
}

install_watchdog() {
    echo "🔧 Installing Gateway Watchdog..."
    bash "$(dirname "$0")/install.sh"
}

uninstall_watchdog() {
    echo "🗑️  Uninstalling Gateway Watchdog..."
    stop_watchdog
    launchctl remove "$PLIST_NAME" 2>/dev/null || true
    rm -f "$PLIST_PATH"
    rm -f "$SCRIPT_PATH"
    echo "✅ Uninstalled"
}

case "${1:-}" in
    start) start_watchdog ;;
    stop) stop_watchdog ;;
    status) status_watchdog ;;
    restart) restart_watchdog ;;
    logs) show_logs ;;
    install) install_watchdog ;;
    uninstall) uninstall_watchdog ;;
    *) show_help ;;
esac
