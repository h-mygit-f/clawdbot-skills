# Clawdbot 自定义技能集合

> 此仓库用于存放 Clawdbot 的自定义技能，包括用户创建的技能和配置。

## 目录结构

```
skills/
├── clawdbot-maintenance/     # Clawdbot 维护命令技能
│   ├── SKILL.md
│   └── references/
│       ├── config.md
│       └── advanced.md
└── ssh-host-manager/         # SSH 主机管理技能
    ├── SKILL.md
    ├── scripts/
    │   └── ssh-manager.sh
    └── references/
        └── configuration.md
```

## 安全说明

⚠️ **重要**: 请勿将包含敏感信息的配置文件上传到此仓库。

### 已加入 .gitignore 的敏感文件

- 主机配置 (`hosts.json`)
- 密码文件
- Token/API Key 文件
- SSH 密钥文件

## 使用方法

### 安装技能

将技能文件夹复制到 Clawdbot 技能目录：

```bash
cp -r skill-name ~/.config/clawdhub/skills/
# 或
cp -r skill-name /path/to/clawd/skills/
```

### SSH 主机管理器

```bash
# 列出主机
ssh-manager list

# 添加主机
ssh-manager add my-server 192.168.1.100 22 root ssh-key

# 执行命令
ssh-manager exec my-server "uname -a"
```

### Clawdbot 维护

```bash
# 重启服务
openclaw-cn gateway restart

# 查看日志
openclaw-cn logs --follow

# 健康检查
openclaw-cn doctor
```

## 添加新技能

1. 在 `skills/` 目录下创建新技能文件夹
2. 包含 `SKILL.md` 文件
3. 确保配置文件使用 `.gitignore` 保护敏感信息
4. 运行测试确保功能正常
5. 提交到版本控制

## 注意事项

- 所有技能在上传前已清理敏感信息
- 用户特定的配置存储在本地，不上传到仓库
- 使用环境变量或加密存储敏感凭证