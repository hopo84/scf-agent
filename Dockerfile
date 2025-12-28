# Python基础镜像
# 使用Alpine版本，体积更小，更稳定
# 如果需要使用其他版本，可以通过参数指定：
# docker build --build-arg PYTHON_IMAGE=python:3.11-slim -t scf-http-server:latest .
ARG PYTHON_IMAGE=python:3.11-alpine
FROM ${PYTHON_IMAGE}

# 设置工作目录
WORKDIR /var/user

# 复制依赖文件
COPY requirements.txt .

# 安装Python依赖
# 优先使用国内镜像源，如果失败自动fallback到官方源
RUN pip install --no-cache-dir -r requirements.txt -i https://pypi.tuna.tsinghua.edu.cn/simple || \
    pip install --no-cache-dir -r requirements.txt -i https://mirrors.aliyun.com/pypi/simple/ || \
    pip install --no-cache-dir -r requirements.txt

# 复制应用代码
COPY app.py .

# 暴露9000端口
EXPOSE 9000

# 使用gunicorn启动应用，确保快速启动
# --bind 0.0.0.0:9000: 监听所有网络接口的9000端口
# --workers 1: 使用1个worker进程（云函数通常单实例）
# --timeout 30: 超时时间30秒
# --access-logfile -: 输出访问日志到标准输出
# --error-logfile -: 输出错误日志到标准错误
CMD ["gunicorn", "--bind", "0.0.0.0:9000", "--workers", "1", "--timeout", "30", "--access-logfile", "-", "--error-logfile", "-", "app:app"]

