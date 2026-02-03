# SSH 主机管理器配置参考

## 配置存储位置

所有主机配置存储在: `~/.config/clawd-ssh/hosts.json`

文件权限: `600` (仅所有者可读写)

## 配置文件格式

```json
{
  "hosts": [
    {
      "name": "my-server",
      "host": "192.168.1.100",
      "port": 22,
      "user": "root",
      "auth_type": "ssh-key",
      "key_file": "~/.ssh/id_rsa",
      "created": "2026-02-03T12:00:00"
    }
  ]
}
```

### 1. 优先使用 SSH 密钥认证

```json
"auth_type": "ssh-key",
"key_file": "~/.ssh/id_rsa"
```

**不要在配置中存储密码！**

### 2. SSH 密钥设置

```bash
# 生成 SSH 密钥
ssh-keygen -t ed25519 -C "your-email@example.com"

# 复制公钥到远程主机
ssh-copy-id user@remote-host
# 或手动添加
cat ~/.ssh/id_ed25519.pub >> ~/.ssh/authorized_keys
```

### 3. 限制私钥权限

```bash
chmod 600 ~/.ssh/id_ed25519
chmod 700 ~/.ssh
```

### 4. 使用 SSH Config (可选补充)

编辑 `~/.ssh/config` 添加主机别名:

```
Host my-server
    HostName 192.168.1.100
    User root
    Port 22
    IdentityFile ~/.ssh/id_ed25519
    StrictHostKeyChecking accept-new
```

## 1Password 集成 (推荐)

对于更高的安全性，可以使用 1Password 存储 SSH 密钥和敏感信息。

### 在 1Password 中存储 SSH 密钥

1. 在 1Password 中创建新的 "Secure Note"
2. 粘贴私钥内容
3. 使用 1Password SSH Agent 功能自动加载

### 使用 1Password CLI 获取凭证

```bash
# 安装 op CLI 后
OP_SESSION=$(op signin my.1password.com user@example.com)
```

## 命令速查

| 操作 | 命令 |
|------|------|
| 列出主机 | `ssh-manager list` |
| 添加主机 | `ssh-manager add <name> <host> <port> <user> <auth_type>` |
| 交互式添加 | `ssh-manager add-interactive` |
| 删除主机 | `ssh-manager remove <name>` |
| 执行命令 | `ssh-manager exec <name> command` |
| 查看帮助 | `ssh-manager help` |

## 常见用例

### 检查服务器资源

```bash
ssh-manager exec my-server "free -h && df -h"
```

### 查看系统信息

```bash
ssh-manager exec my-server "uname -a && lsb_release -a"
```

### 检查服务状态

```bash
ssh-manager exec my-server "systemctl status nginx"
```

### 批量更新多台主机

```bash
for host in server1 server2 server3; do
    ssh-manager exec $host "sudo apt update && sudo apt upgrade -y"
done
```

## 故障排除

### 连接被拒绝

- 检查 SSH 服务是否运行: `ssh user@host`
- 确认端口和防火墙设置

### 权限被拒绝

- 验证 SSH 密钥已添加到远程主机
- 检查私钥文件权限 (应为 600)
- 确认用户名正确

### Host key 验证失败

- 首次连接时选择接受新的 host key
- 或设置 `StrictHostKeyChecking=accept-new`