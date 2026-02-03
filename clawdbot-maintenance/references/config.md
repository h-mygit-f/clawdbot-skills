# Clawdbot 配置文件详解

## 配置文件位置

- **主配置**: `~/.claude/claude_desktop_config.json`
- **网关配置**: `~/.claude/openclaw.json`
- **环境变量**: `~/.claude/.env`

## 核心配置项

```json
{
  "gateway": {
    "mode": "local",           // 模式: local/remote
    "bind": "loopback",        // 绑定: loopback/lan/auto
    "port": 19001,             // WebSocket 端口
    "token": "your-token"      // 认证令牌
  },
  "channels": {
    "telegram": {
      "enabled": true,
      "token": "your-bot-token"
    },
    "discord": { ... },
    "whatsapp": { ... }
  },
  ".defaultModel": "nebius/MiniMax-M2.1",
  " Reasoning": false
}
```

## 常用配置操作

### 获取配置
```bash
openclaw-cn config get gateway.port
openclaw-cn config get channels.telegram.token
```

### 设置配置
```bash
openclaw-cn config set gateway.port 19002
openclaw-cn config set defaultModel "claude-sonnet-4"
```

### 重置配置
```bash
openclaw-cn config unset gateway.token
```

## 环境变量

| 变量 | 说明 |
|------|------|
| `OPENCLAW_GATEWAY_TOKEN` | 网关认证令牌 |
| `OPENCLAW_GATEWAY_URL` | 远程网关地址 |
| `OPENCLAW_CONFIG_PATH` | 配置文件路径 |

## 通道配置示例

### Telegram
```json
{
  "channels": {
    "telegram": {
      "enabled": true,
      "token": "123456:ABC-DEF1234ghIkl-zyx57W2v1u123ew11",
      "allowedUsers": ["user1", "user2"]
    }
  }
}
```

### Discord
```json
{
  "channels": {
    "discord": {
      "enabled": true,
      "token": "your-bot-token",
      "guildId": "123456789",
      "defaultChannel": "general"
    }
  }
}
```

### WhatsApp
```json
{
  "channels": {
    "whatsapp": {
      "enabled": true,
      "instanceId": "your-instance",
      "token": "your-token"
    }
  }
}
```

## 模型配置

```json
{
  "models": {
    "default": "nebius/MiniMax-M2.1",
    "reasoning": "claude-sonnet-4",
    "vision": "gpt-4o"
  },
  "modelDefaults": {
    "temperature": 0.7,
    "maxTokens": 4096
  }
}
```

## 会话配置

```json
{
  "sessions": {
    "defaultTimeout": 3600,
    "maxConcurrent": 5,
    "autoSave": true,
    "workspaceDir": "/root/clawd"
  }
}
```

## 技能配置

```json
{
  "skills": {
    "enabled": true,
    "dir": "~/.config/clawdhub/skills",
    "autoUpdate": true
  }
}
```

## 故障排查配置

```bash
# 查看完整配置
openclaw-cn config get

# 导出配置备份
cp ~/.claude/openclaw.json ~/.claude/openclaw.json.bak

# 恢复配置
cp ~/.claude/openclaw.json.bak ~/.claude/openclaw.json
```

## 高级配置

### 自定义端口
```bash
openclaw-cn gateway --port 19002 run
```

### 局域网访问
```bash
openclaw-cn gateway --bind lan run
```

### 开发模式
```bash
openclaw-cn --dev gateway run
```

### Tailscale 暴露
```bash
openclaw-cn gateway --tailscale serve run
openclaw-cn gateway --tailscale funnel run
```

## 配置文件权限

```bash
# 确保配置文件权限正确
chmod 600 ~/.claude/openclaw.json
chmod 600 ~/.claude/.env
```