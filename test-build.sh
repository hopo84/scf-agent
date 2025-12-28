#!/bin/bash
# 构建测试脚本

set -e

echo "开始构建Docker镜像..."
echo "当前目录: $(pwd)"
echo "Dockerfile内容预览:"
head -10 Dockerfile
echo "..."

# 尝试构建
if docker build -t scf-http-server:latest .; then
    echo "✅ 镜像构建成功!"

    # 显示镜像信息
    echo ""
    echo "镜像信息:"
    docker images scf-http-server:latest

    # 测试容器是否能启动
    echo ""
    echo "测试容器启动..."
    if docker run -d --name scf-test -p 9000:9000 scf-http-server:latest; then
        echo "✅ 容器启动成功!"

        # 等待几秒让服务启动
        sleep 3

        # 测试健康检查接口
        echo ""
        echo "测试健康检查接口..."
        if curl -s http://localhost:9000/health | grep -q "healthy"; then
            echo "✅ 健康检查通过!"
        else
            echo "❌ 健康检查失败"
        fi

        # 清理测试容器
        docker stop scf-test && docker rm scf-test
        echo "✅ 测试完成，已清理测试容器"
    else
        echo "❌ 容器启动失败"
        docker rm scf-test 2>/dev/null || true
    fi

else
    echo "❌ 镜像构建失败"
    echo ""
    echo "请尝试以下解决方案:"
    echo "1. 检查网络连接"
    echo "2. 尝试其他镜像源:"
    echo "   docker build --build-arg PYTHON_IMAGE=python:3.11-slim -t scf-http-server:latest ."
    echo "   docker build --build-arg PYTHON_IMAGE=docker.mirrors.ustc.edu.cn/library/python:3.11-slim -t scf-http-server:latest ."
    echo "3. 配置Docker镜像加速器后重试"
    exit 1
fi
