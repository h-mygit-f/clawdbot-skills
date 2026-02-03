# Clawdbot 高级运维

## 1. 服务管理进阶

### 前后台切换

```bash
# 前台运行 (可按 Ctrl+C 停止)
openclaw-cn gateway run

# 后台运行
openclaw-cn gateway start

# 停止服务
openclaw-cn gateway stop

# 重启服务
openclaw-cn gateway restart
```

### 自定义端口和绑定

```bash
# 指定端口
openclaw-cn gateway --port 19002 start

# 绑定到局域网
openclaw-cn gateway --bind lan start

# 绑定到所有接口
openclaw-cn gateway --bind custom --host 0.0.0.0 start

# 开发模式 (独立配置)
openclaw-cn --dev gateway start
```

### 强制操作

```bash
# 强制杀死占用端口的进程后启动
openclaw-cn gateway --force start

# 重置开发配置
openclaw-cn --dev --reset gateway start
```

## 2. 日志管理

### 查看日志

```bash
# 实时日志
openclaw-cn logs -f

# 最近100行
openclaw-cn logs --tail 100

# 过滤错误
openclaw-cn logs | grep -i error

# 过滤特定关键词
openclaw-cn logs | grep -i "telegram\|discord"

# 保存到文件
openclaw-cn logs > clawd.log
```

### 日志级别

```bash
# 详细模式
openclaw-cn gateway --verbose run

# WebSocket 日志
openclaw-cn gateway --ws-log full run
openclaw-cn gateway --ws-log compact run
```

## 3. 多实例管理

### 开发模式 (独立端口)

```bash
# 开发模式 - 使用 19001 端口
openclaw-cn --dev gateway start

# 生产模式 - 使用主配置端口
openclaw-cn gateway start
```

### 不同配置

```bash
# 使用命名配置
openclaw-cn --profile testing gateway start
openclaw-cn --profile production gateway start
```

## 4. 网关健康检查

```bash
# 完整健康检查
openclaw-cn gateway health

# 连通性检测
openclaw-cn gateway probe

# 发现网关
openclaw-cn gateway discover

# 完整诊断
openclaw-cn doctor
```

## 5. 会话高级操作

### 会话列表

```bash
# 列出所有会话
openclaw-cn agents list

# 列出活跃会话
openclaw-cn agents list --active

# 查看会话详情
openclaw-cn agents describe <session-id>
```

### 会话控制

```bash
# 终止单个会话
openclaw-cn agents kill <session-id>

# 终止所有会话
openclaw-cn agents kill --all

# 将会话发送到前台
openclaw-cn agents attach <session-id>
```

### 会话清理

```bash
# 清理过期会话
openclaw-cn agents cleanup

# 查看会话存储位置
openclaw-cn agents list --json | jq -r '.[].workspace'
```

## 6. 网关方法调用

```bash
# 获取网关信息
openclaw-cn gateway call gateway.info

# 获取配置
openclaw-cn gateway call config.get

# 发送测试消息
openclaw-cn gateway call message.send --to telegram --message "test"
```

## 7. 数据备份与恢复

### 配置备份

```bash
# 备份配置
cp ~/.claude/openclaw.json ~/.claude/openclaw.json.$(date +%Y%m%d)

# 备份工作区
tar -czf clawd-backup-$(date +%Y%m%d).tar.gz /root/clawd

# 备份全部数据
tar -czf all-backup-$(date +%Y%m%d).tar.gz ~/.claude
```

### 数据恢复

```bash
# 恢复配置
cp ~/.claude/openclaw.json.20260203 ~/.claude/openclaw.json

# 重启服务
openclaw-cn gateway restart
```

## 8. 网络诊断

### 连接测试

```bash
# 测试网关连通性
curl http://localhost:19001/health

# 测试 WebSocket
wscat -c ws://localhost:19001

# 测试通道连接
openclaw-cn doctor -v
```

### 端口检测

```bash
# 检查端口占用
lsof -i :19001

# 检查服务状态
systemctl status openclaw-cn-gateway

# 查看监听端口
netstat -tlnp | grep 19001
```

## 9. 性能监控

### 查看资源使用

```bash
# 查看进程
ps aux | grep openclaw-cn

# 查看内存
pm2 monit  # 如果使用 PM2

# 查看连接数
netstat -an | grep 19001 | wc -l
```

### 日志分析

```bash
# 分析错误频率
openclaw-cn logs | grep -c "ERROR"

# 分析响应时间
openclaw-cn logs | grep -oP "\d+ms" | sort -rn | head
```

## 10. 故障处理

### 常见问题

#### 端口被占用
```bash
# 查找占用进程
lsof -i :19001

# 杀掉进程
kill <PID>

# 或强制启动
openclaw-cn gateway --force start
```

#### 启动失败
```bash
# 查看详细错误
openclaw-cn gateway --verbose run

# 检查配置文件
openclaw-cn config get | jq

# 检查权限
ls -la ~/.claude/
```

#### 连接被拒绝
```bash
# 检查服务状态
openclaw-cn gateway status

# 检查防火墙
iptables -L -n | grep 19001
ufw status
```

#### Token 过期
```bash
# 重新配置 Token
openclaw-cn config set gateway.token "new-token"

# 或重新认证
openclaw-cn configure
```

## 11. 性能优化

### 增加文件描述符

```bash
# 临时
ulimit -n 65535

# 永久 (/etc/security/limits.conf)
* soft nofile 65535
* hard nofile 65535
```

### 优化 WebSocket

```bash
# 增加超时时间
openclaw-cn config set gateway.timeout 300

# 启用压缩
openclaw-cn config set gateway.compression true
```

## 12. 安全加固

### 限制访问

```bash
# 仅本地访问
openclaw-cn gateway --bind loopback start

# 使用强 Token
openclaw-cn config set gateway.token "$(openssl rand -hex 32)"
```

### 日志审计

```bash
# 启用访问日志
openclaw-cn config set gateway.accessLog true

# 设置告警
openclaw-cn config set gateway.alertThreshold 1000
```