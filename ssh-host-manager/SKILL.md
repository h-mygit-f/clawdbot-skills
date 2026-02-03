---
name: ssh-host-manager
description: |
  SSH 远程主机管理工具。通过 SSH 连接到远程主机并执行命令，支持多台主机管理。
  
  功能:
  - 添加/删除/列出远程主机
  - SSH 连接并执行命令
  - 安全存储主机配置
  
  使用场景:
  - 需要通过命令行管理远程 Linux/macOS 服务器
  - 批量执行命令或多台主机运维
  - 获取远程主机状态信息

metadata:
  clawdbot:
    emoji: 🔐
    requires:
      bins: ["ssh", "python3", "yaml"]  # PyYAML for config
    install:
      - id: deps
        kind: manual
        label: Install dependencies (ssh, python3, PyYAML)
        command: |
          # Ubuntu/Debian
          sudo apt install openssh-client python3-pip
          pip3 install pyyaml
          
          # macOS (ssh included)
          pip3 install pyyaml