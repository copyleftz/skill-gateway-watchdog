# Gateway Watchdog for OpenClaw

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

自动监控和保活 OpenClaw Gateway 的守护进程。当 gateway 意外崩溃或停止时，自动在 30 秒内重启。

## ✨ 特性

- 🔄 **自动重启**: Gateway 停止后 30 秒内自动恢复
- 📊 **健康检查**: 每 30 秒检测一次 gateway 状态
- 🖥️ **开机自启**: macOS LaunchAgent 自动启动
- 📜 **日志记录**: 详细记录每次重启事件
- 🛠️ **简单控制**: 一键启动/停止/查看状态

## 🚀 快速开始

### 安装

```bash
# 通过 OpenClaw CLI 安装
openclaw skill install gateway-watchdog

# 或手动安装
git clone https://github.com/openclaw/skill-gateway-watchdog.git
cd skill-gateway-watchdog
bash scripts/install.sh
```

### 使用

```bash
# 查看状态
~/.openclaw/scripts/watchdog-ctl.sh status

# 启动监控
~/.openclaw/scripts/watchdog-ctl.sh start

# 停止监控
~/.openclaw/scripts/watchdog-ctl.sh stop

# 查看日志
~/.openclaw/scripts/watchdog-ctl.sh logs
```

## 📋 要求

- macOS (支持 LaunchAgent)
- OpenClaw >= 2026.4.9
- Node.js >= 22.14.0

## 🏗️ 工作原理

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

Watchdog 每 30 秒通过 HTTP 请求检查 Gateway 健康状态。如果检测到 Gateway 无响应，将自动执行 `openclaw gateway start` 命令恢复服务。

## 📖 详细文档

查看 [SKILL.md](SKILL.md) 获取完整文档。

## 📝 日志

- Watchdog 日志: `~/.openclaw/logs/gateway-watchdog.log`
- LaunchAgent 日志: `~/.openclaw/logs/watchdog-launchd.log`

## 🤝 贡献

欢迎提交 Issue 和 Pull Request！

1. Fork 本仓库
2. 创建特性分支 (`git checkout -b feature/AmazingFeature`)
3. 提交更改 (`git commit -m 'Add some AmazingFeature'`)
4. 推送到分支 (`git push origin feature/AmazingFeature`)
5. 打开 Pull Request

## 📄 许可证

MIT License - 详见 [LICENSE](LICENSE) 文件

## 🔗 相关链接

- [OpenClaw 官方文档](https://docs.openclaw.ai)
- [OpenClaw GitHub](https://github.com/openclaw/openclaw)
- [Skill Hub](https://clawhub.com)

---

Made with ❤️ by OpenClaw Community