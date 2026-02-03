---
name: clawdbot-maintenance
description: |
  Clawdbot 系统维护和常用命令参考。
  
  当用户询问如何操作 Clawdbot 时使用，包括：
  - 服务启动/停止/重启
  - 配置管理
  - 更新流程
  - 故障排查
  - 重置/卸载
  - 技能管理
  - 记忆管理
  
  常见场景：
  - "如何重启你"
  - "如何重置对话"
  - "如何更新"
  - "查看日志"
  - "如何配置"
---

# Clawdbot 维护命令手册

## 快速索引

| 需求 | 命令 | 页码 |
|------|------|------|
| 重启 Clawdbot | `openclaw-cn gateway restart` | §1 |
| 重置对话/会话 | `openclaw-cn agents kill <id>` | §3 |
| 更新 Clawdbot | 遵循三阶段流程 | §2 |
| 查看状态 | `openclaw-cn gateway status` | §1 |
| 查看日志 | `openclaw-cn logs` | §3 |
| 配置设置 | `openclaw-cn config` | §1 |
| 健康检查 | `openclaw-cn doctor` | §3 |
| 安装技能 | `clawdhub install <name>` | §4 |

---

## §1 基础运维

### 网关服务控制

```bash
# 启动/停止/重启
openclaw-cn gateway start
openclaw-cn gateway stop
openclaw-cn gateway restart

# 查看状态
openclaw-cn gateway status

# 前台运行 (调试)
openclaw-cn gateway run --verbose

# 配置
openclaw-cn config                    # 交互式向导
openclaw-cn config get <path>         # 获取值
openclaw-cn config set <path> <val>   # 设置值
openclaw-cn configure                 # 完整配置
```

### 参数说明

- `--force` - 强制杀死占用端口的进程
- `--verbose` - 显示详细日志
- `--port <port>` - 指定端口
- `--bind <mode>` - 绑定模式 (loopback/lan/auto)

---

## §2 更新流程 (重要)

⚠️ **必须严格遵循三阶段流程！**

### 第一阶段：审计
```bash
cd /usr/local/lib/node_modules/openclaw-cn
git fetch origin
git diff HEAD...origin/main --stat
```

### 第二阶段：确认内容
向上游拉取后，生成安全评估报告，包括：
- 新增/修改文件
- 依赖变更
- 高风险项

### 第三阶段：执行 (需用户确认)
```bash
openclaw-cn gateway update.run
```

---

## §3 故障排查

| 命令 | 功能 |
|------|------|
| `openclaw-cn gateway health` | 健康状态 |
| `openclaw-cn gateway probe` | 连通性检测 |
| `openclaw-cn gateway discover` | 发现网关 |
| `openclaw-cn doctor` | 完整检查+修复 |
| `openclaw-cn logs` | 查看日志 |

### 常用诊断
```bash
# 查看日志 (最近200行)
openclaw-cn logs

# 实时跟踪日志
openclaw-cn logs --follow

# 指定行数
openclaw-cn logs --limit 100

# 过滤错误
openclaw-cn logs | grep -i error

# 过滤特定内容
openclaw-cn logs | grep -i "telegram\|error"

# JSON 格式输出
openclaw-cn logs --json

# 保存日志到文件
openclaw-cn logs > clawd.log
```

---

## §4 技能管理

### ClawdHub (官方技能市场)
```bash
clawdhub search <关键词>   # 搜索技能
clawdhub install <name>    # 安装技能
clawdhub update            # 更新所有技能
clawdhub update <name>     # 更新指定技能
clawdhub publish <path>    # 发布技能
```

### 手动安装
将技能文件夹放入 `~/.config/clawdhub/skills/` 或项目 `skills/` 目录

---

## §5 会话管理

```bash
# 列出会话
openclaw-cn agents list

# 终止会话
openclaw-cn agents kill <session-id>

# 重置整个配置 (保留 CLI)
openclaw-cn reset

# 发送消息
openclaw-cn message send --to <channel> --message "内容"
```

---

## §6 记忆管理

```bash
# 搜索记忆
openclaw-cn memory search <query>

# 列出记忆文件
openclaw-cn memory list

# 读取记忆
openclaw-cn memory get <file>

# 手动编辑 (长期记忆)
vim ~/.claude/MEMORY.md
```

---

## §7 常用运维组合

```bash
# 每日检查
openclaw-cn gateway status && openclaw-cn doctor

# 完全重启
openclaw-cn gateway stop && openclaw-cn gateway start

# 查看配置
openclaw-cn config get

# 紧急重置 (需谨慎)
openclaw-cn reset --force
```

---

## §8 服务卸载

```bash
# 卸载网关服务 (保留 CLI)
openclaw-cn gateway uninstall

# 完全卸载 (保留 CLI 安装)
openclaw-cn uninstall

# 完全重置
openclaw-cn reset
```

---

## §9 SSH 主机管理技能

独立技能：`ssh-host-manager`

```bash
# 列出主机
ssh-manager list

# 添加主机
ssh-manager add <name> <host> <port> <user> <auth_type>

# 执行命令
ssh-manager exec <host-name> "command"

# 交互式添加
ssh-manager add-interactive
```

---

## 快速参考表

| 操作 | 命令 |
|------|------|
| 重启 Clawdbot | `openclaw-cn gateway restart` |
| 重置对话 | `openclaw-cn agents kill <id>` |
| 检查状态 | `openclaw-cn gateway status` |
| 查看日志 | `openclaw-cn logs -f` |
| 健康检查 | `openclaw-cn doctor` |
| 配置设置 | `openclaw-cn config` |
| 更新 | 遵循 §2 三阶段流程 |
| 安装技能 | `clawdhub install <name>` |

---

## 参考文档

- 详细配置: [CONFIG.md](references/config.md)
- 高级运维: [ADVANCED.md](references/advanced.md)
- 安全更新: 使用 `secure-update-audit` 技能