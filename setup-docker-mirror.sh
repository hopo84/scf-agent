#!/bin/bash
# Docker镜像加速器配置脚本

set -e

# 检查是否为macOS
if [[ "$OSTYPE" == "darwin"* ]]; then
    echo "检测到macOS系统"
    echo "请按照以下步骤配置Docker Desktop镜像加速器："
    echo ""
    echo "1. 打开Docker Desktop"
    echo "2. 点击右上角齿轮图标 -> Docker Engine"
    echo "3. 在 'registry-mirrors' 数组中添加以下镜像地址："
    echo "   ["
    echo "     \"https://registry.docker-cn.com\","
    echo "     \"https://docker.mirrors.ustc.edu.cn\","
    echo "     \"https://hub-mirror.c.163.com\""
    echo "   ]"
    echo "4. 点击 'Apply & Restart' 重启Docker"
    echo ""
    echo "配置完成后重新运行构建命令："
    echo "docker build -t scf-http-server:latest ."
    exit 0
fi

# Linux系统配置
echo "检测到Linux系统，开始配置Docker镜像加速器..."

# 备份原有配置
if [ -f /etc/docker/daemon.json ]; then
    cp /etc/docker/daemon.json /etc/docker/daemon.json.backup
    echo "已备份原有配置到 /etc/docker/daemon.json.backup"
fi

# 创建或更新daemon.json
cat > /etc/docker/daemon.json << EOF
{
  "registry-mirrors": [
    "https://registry.docker-cn.com",
    "https://docker.mirrors.ustc.edu.cn",
    "https://hub-mirror.c.163.com",
    "https://registry.cn-hangzhou.aliyuncs.com"
  ]
}
EOF

echo "Docker镜像加速器配置完成！"

# 重启Docker服务
if command -v systemctl &> /dev/null; then
    echo "重启Docker服务..."
    sudo systemctl daemon-reload
    sudo systemctl restart docker
elif command -v service &> /dev/null; then
    echo "重启Docker服务..."
    sudo service docker restart
else
    echo "请手动重启Docker服务"
fi

echo ""
echo "配置验证："
docker info | grep -A 10 "Registry Mirrors"
echo ""
echo "现在可以运行构建命令："
echo "docker build -t scf-http-server:latest ."
