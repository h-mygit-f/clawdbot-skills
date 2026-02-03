#!/bin/bash
# SSH 主机管理工具
# 用法: ./ssh-manager.sh <command> [args...]

CONFIG_DIR="$HOME/.config/clawd-ssh"
CONFIG_FILE="$CONFIG_DIR/hosts.json"

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# 初始化配置目录
init_config() {
    mkdir -p "$CONFIG_DIR"
    chmod 700 "$CONFIG_DIR"
    if [ ! -f "$CONFIG_FILE" ]; then
        echo '{"hosts": []}' > "$CONFIG_FILE"
        chmod 600 "$CONFIG_FILE"
    fi
}

# 列出所有主机
list_hosts() {
    init_config
    echo -e "${GREEN}已配置的主机:${NC}"
    python3 -c "
import json
try:
    with open('$CONFIG_FILE') as f:
        data = json.load(f)
    hosts = data.get('hosts', [])
    if not hosts:
        print('  没有配置的主机')
    for i, h in enumerate(hosts, 1):
        print(f'{i}. {h[\"name\"]} - {h[\"user\"]}@{h[\"host\"]}:{h.get(\"port\", 22)}')
        print(f'   认证: {h.get(\"auth_type\", \"ssh-key\")}')
except Exception as e:
    print(f'读取配置失败: {e}')
"
}

# 添加主机
add_host() {
    local name="$1"
    local host="$2"
    local port="${3:-22}"
    local user="$4"
    local auth_type="$5"
    
    if [ -z "$name" ] || [ -z "$host" ] || [ -z "$user" ]; then
        echo -e "${RED}错误: 缺少必要参数${NC}"
        echo "用法: add <name> <host> <port> <user> <auth_type>"
        return 1
    fi
    
    init_config
    
    python3 << PYEOF
import json

with open('$CONFIG_FILE') as f:
    data = json.load(f)

hosts = data.get('hosts', [])

# 检查是否已存在
for h in hosts:
    if h['name'] == '$name':
        print(f'主机 "$name" 已存在')
        exit(1)

import datetime
hosts.append({
    'name': '$name',
    'host': '$host',
    'port': int('$port'),
    'user': '$user',
    'auth_type': '$auth_type' if '$auth_type' else 'ssh-key',
    'created': datetime.datetime.now().isoformat()
})

data['hosts'] = hosts

with open('$CONFIG_FILE', 'w') as f:
    json.dump(data, f, indent=2)

print(f'已添加主机: $name ($user@$host:$port)')
PYEOF
}

# 删除主机
remove_host() {
    local name="$1"
    
    if [ -z "$name" ]; then
        echo -e "${RED}错误: 请指定主机名${NC}"
        echo "用法: remove <name>"
        return 1
    fi
    
    init_config
    
    python3 << PYEOF
import json

with open('$CONFIG_FILE') as f:
    data = json.load(f)

hosts = data.get('hosts', [])
new_hosts = [h for h in hosts if h['name'] != '$name']

if len(new_hosts) == len(hosts):
    print(f'未找到主机: $name')
    exit(1)

data['hosts'] = new_hosts

with open('$CONFIG_FILE', 'w') as f:
    json.dump(data, f, indent=2)

print(f'已删除主机: $name')
PYEOF
}

# 获取主机配置
get_host() {
    local name="$1"
    
    python3 << PYEOF
import json
import sys

with open('$CONFIG_FILE') as f:
    data = json.load(f)

hosts = {h['name']: h for h in data.get('hosts', [])}
host = hosts.get('$name')

if not host:
    print(f'NOT_FOUND:{name}')
    sys.exit(1)

print(f"HOST:{host['host']}")
print(f"PORT:{host.get('port', 22)}")
print(f"USER:{host['user']}")
print(f"AUTH:{host.get('auth_type', 'ssh-key')}")
print(f"KEY:{host.get('key_file', '')}")
PYEOF
}

# 执行命令
exec_command() {
    local name="$1"
    shift
    local cmd="$@"
    
    if [ -z "$name" ] || [ -z "$cmd" ]; then
        echo -e "${RED}错误: 缺少参数${NC}"
        echo "用法: exec <host-name> <command>"
        return 1
    fi
    
    init_config
    
    python3 << PYEOF
import json
import subprocess
import sys

with open('$CONFIG_FILE') as f:
    data = json.load(f)

hosts = {h['name']: h for h in data.get('hosts', [])}
host = hosts.get('$name')

if not host:
    print(f'未找到主机: $name', file=sys.stderr)
    sys.exit(1)

cmd = '''$cmd'''
user = host['user']
host_addr = host['host']
port = host.get('port', 22)
auth = host.get('auth_type', 'ssh-key')

# 构建 SSH 命令
if auth == 'ssh-key':
    key_file = host.get('key_file', '~/.ssh/id_rsa')
    ssh_cmd = [
        'ssh', '-o', 'StrictHostKeyChecking=accept-new',
        '-o', 'BatchMode=yes',
        '-i', key_file,
        f'{user}@{host_addr}', '-p', str(port), cmd
    ]
else:
    # 使用 sshpass 进行密码认证
    password = host.get('password', '')
    ssh_cmd = [
        'sshpass', '-p', password,
        'ssh', '-o', 'StrictHostKeyChecking=accept-new',
        '-o', 'PubkeyAuthentication=no',
        '-o', 'PreferredAuthentications=password',
        '-o', 'BatchMode=no',
        f'{user}@{host_addr}', '-p', str(port), cmd
    ]

print(f'[$name] 执行: {cmd}')
print('---')
result = subprocess.run(ssh_cmd, capture_output=True, text=True)
print(result.stdout)
if result.stderr:
    print(result.stderr, file=sys.stderr)
sys.exit(result.returncode)
PYEOF
}

# 交互式添加主机
interactive_add() {
    echo -e "${YELLOW}添加新主机${NC}"
    read -p "主机名 (标识): " name
    read -p "IP地址/域名: " host
    read -p "端口 (默认22): " port
    port=${port:-22}
    read -p "用户名: " user
    read -p "认证方式 (1=SSH密钥, 2=密码): " auth_type
    
    if [ "$auth_type" = "2" ]; then
        auth_type="password"
        echo -e "${YELLOW}警告: 密码认证安全性较低，推荐使用 SSH 密钥${NC}"
    else
        auth_type="ssh-key"
    fi
    
    add_host "$name" "$host" "$port" "$user" "$auth_type"
    
    if [ "$auth_type" = "ssh-key" ]; then
        read -p "私钥文件路径 (默认~/.ssh/id_rsa): " key_file
        if [ -n "$key_file" ]; then
            python3 << PYEOF
import json
with open('$CONFIG_FILE') as f:
    data = json.load(f)
for h in data['hosts']:
    if h['name'] == '$name':
        h['key_file'] = '$key_file'
with open('$CONFIG_FILE', 'w') as f:
    json.dump(data, f, indent=2)
PYEOF
        fi
    fi
}

# 显示帮助
show_help() {
    cat << EOF
SSH 主机管理器

用法:
    \$(basename \$0) list                    # 列出所有主机
    \$(basename \$0) add <name> <host> <port> <user> <auth_type>  # 添加主机
    \$(basename \$0) remove <name>           # 删除主机
    \$(basename \$0) exec <name> <command>   # 执行命令
    \$(basename \$0) add-interactive         # 交互式添加主机
    \$(basename \$0) help                    # 显示此帮助

配置文件: $CONFIG_FILE

认证方式:
    ssh-key  - SSH 密钥认证 (推荐)
    password - 密码认证

示例:
    \$(basename \$0) add my-server 192.168.1.100 22 root ssh-key
    \$(basename \$0) exec my-server "uname -a"
    \$(basename \$0) exec my-server "df -h"
EOF
}

# 主入口
case "$1" in
    list)
        list_hosts
        ;;
    add)
        add_host "$2" "$3" "$4" "$5" "$6"
        ;;
    remove)
        remove_host "$2"
        ;;
    exec)
        shift
        exec_command "$@"
        ;;
    add-interactive)
        interactive_add
        ;;
    help|--help|-h)
        show_help
        ;;
    *)
        echo -e "${RED}未知命令: $1${NC}"
        show_help
        exit 1
        ;;
esac