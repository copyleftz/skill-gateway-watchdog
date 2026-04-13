---
name: gateway-watchdog
description: Auto-restart OpenClaw Gateway when it crashes or stops unexpectedly. Monitors gateway health every 30 seconds and automatically recovers from failures. Essential for remote access scenarios where you need your AI agent available 24/7 without manual intervention.
---

# Gateway Watchdog

自动监控和保活 OpenClaw Gateway 的守护进程。当 gateway 意外崩溃或停止时，自动在 30 秒内重启。

## Features

- 🔄 **自动重启**: Gateway 停止后 30 秒内自动恢复
- 📊 **健康检查**: 每 30 秒检测一次 gateway 状态
- 🖥️ **开机自启**: macOS LaunchAgent 自动启动
- 📜 **日志记录**: 详细记录每次重启事件
- 🛠️ **简单控制**: 一键启动/停止/查看状态

## Architecture

```
┌─────────────────┐     ┌──────────────┐     ┌─────────────┐
│  OpenClaw Agent │◄───►│   Gateway    │◄───►│   Client    │
│    (本地/远程)   │     │  (127.0.0.1) │     │ (你的设备)  │
└─────────────────┘     └──────┬───────┘     └─────────────┘
                               │
                      ┌────────▼────────┐
                      │  Watchdog       │
                      │  (每30秒检测)   │
                      └─────────────────┘
```

## Installation

### 1. Clone and install

```bash
cd ~/.openclaw/workspace/skills
git clone https://github.com/openclaw/skill-gateway-watchdog.git
cd skill-gateway-watchdog
bash scripts/install.sh
```

### 2. 自动安装（推荐）

```bash
openclaw skill install gateway-watchdog
```

## Usage

### 基本命令

```bash
# 查看状态
~/.openclaw/scripts/watchdog-ctl.sh status

# 启动监控
~/.openclaw/scripts/watchdog-ctl.sh start

# 停止监控
~/.openclaw/scripts/watchdog-ctl.sh stop

# 重启监控
~/.openclaw/scripts/watchdog-ctl.sh restart

# 查看实时日志
~/.openclaw/scripts/watchdog-ctl.sh logs
```

### 检查运行状态

```bash
# 查看 watchdog 是否在运行
launchctl list | grep openclaw

# 查看 gateway 端口
lsof -i :18789

# 查看日志
tail -f ~/.openclaw/logs/gateway-watchdog.log
```

## Configuration

### 修改检查间隔

编辑 `~/.openclaw/scripts/gateway-watchdog.sh`：

```bash
# 默认 30 秒，可修改为 60 秒
sleep 60
```

### 自定义日志路径

```bash
# 编辑 watchdog 脚本
LOG_FILE="/your/custom/path/watchdog.log"
```

## Troubleshooting

### Gateway 无法启动

```bash
# 检查 Node.js 版本
node --version  # 需要 >= 22.14.0

# 检查配置
openclaw doctor

# 手动启动 gateway
openclaw gateway start
```

### Watchdog 无法启动

```bash
# 检查权限
ls -la ~/.openclaw/scripts/gateway-watchdog.sh
chmod +x ~/.openclaw/scripts/gateway-watchdog.sh

# 检查 plist 权限
launchctl unload ~/Library/LaunchAgents/com.openclaw.gateway-watchdog.plist
launchctl load ~/Library/LaunchAgents/com.openclaw.gateway-watchdog.plist
```

### 查看错误日志

```bash
# Watchdog 日志
tail -f ~/.openclaw/logs/gateway-watchdog.log

# LaunchAgent 错误日志
tail -f ~/.openclaw/logs/watchdog-launchd-error.log

# OpenClaw 日志
tail -f /tmp/openclaw/openclaw-$(date +%Y-%m-%d).log
```

## Files

| 文件 | 路径 | 说明 |
|------|------|------|
| `watchdog.sh` | `~/.openclaw/scripts/gateway-watchdog.sh` | 核心监控脚本 |
| `watchdog-ctl.sh` | `~/.openclaw/scripts/watchdog-ctl.sh` | 控制脚本 |
| `watchdog.plist` | `~/Library/LaunchAgents/com.openclaw.gateway-watchdog.plist` | macOS 服务配置 |

## Uninstallation

```bash
# 停止并卸载
~/.openclaw/scripts/watchdog-ctl.sh uninstall

# 或手动清理
launchctl unload ~/Library/LaunchAgents/com.openclaw.gateway-watchdog.plist
rm ~/Library/LaunchAgents/com.openclaw.gateway-watchdog.plist
rm ~/.openclaw/scripts/gateway-watchdog.sh
rm ~/.openclaw/scripts/watchdog-ctl.sh
```

## Requirements

- macOS (LaunchAgent)
- OpenClaw >= 2026.4.9
- Node.js >= 22.14.0

## License

MIT License - OpenClaw Community

## Contributing

欢迎提交 PR 和 Issue！

1. Fork 本仓库
2. 创建特性分支 (`git checkout -b feature/AmazingFeature`)
3. 提交更改 (`git commit -m 'Add some AmazingFeature'`)
4. 推送到分支 (`git push origin feature/AmazingFeature`)
5. 打开 Pull Request
