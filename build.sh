#!/bin/bash
# Docker镜像构建脚本，支持切换镜像源

set -e

# 默认使用官方镜像
IMAGE_BASE="python:3.11-slim"

# 检查命令行参数
if [ "$1" == "--use-mirror" ]; then
    # 使用网易镜像源
    IMAGE_BASE="hub-mirror.c.163.com/library/python:3.11-slim"
    echo "使用网易镜像源: $IMAGE_BASE"
elif [ "$1" == "--use-ustc" ]; then
    # 使用中科大镜像源
    IMAGE_BASE="docker.mirrors.ustc.edu.cn/library/python:3.11-slim"
    echo "使用中科大镜像源: $IMAGE_BASE"
else
    echo "使用官方镜像（如果配置了镜像加速器会自动使用）: $IMAGE_BASE"
    echo "如果下载失败，请使用: $0 --use-mirror 或 $0 --use-ustc"
fi

# 创建临时Dockerfile
sed "s|FROM python:3.11-slim|FROM $IMAGE_BASE|" Dockerfile > Dockerfile.tmp

# 构建镜像
echo "开始构建镜像..."
docker build -f Dockerfile.tmp -t scf-http-server:latest .

# 清理临时文件
rm -f Dockerfile.tmp

echo "镜像构建完成: scf-http-server:latest"

