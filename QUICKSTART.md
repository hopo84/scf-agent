# 快速开始指南

## 5分钟快速上手

### 1. 本地开发测试

```bash
# 安装依赖
pip install -r requirements.txt

# 启动服务
python app.py

# 在浏览器打开 http://localhost:9000/
```

### 2. Docker本地测试

```bash
# 构建镜像
docker build -t scf-http-server:latest .

# 运行容器
docker run -d --name scf-test -p 9000:9000 scf-http-server:latest

# 测试接口
curl http://localhost:9000/health

# 查看日志
docker logs scf-test

# 停止并删除容器
docker stop scf-test && docker rm scf-test
```

### 3. 测试所有API接口

```bash
# 运行API测试脚本
chmod +x test_api.sh
./test_api.sh

# 查看详细输出
VERBOSE=1 ./test_api.sh
```

### 4. 部署到腾讯云SCF

#### 方式一：使用控制台（推荐新手）

1. **准备镜像**
   ```bash
   # 构建镜像
   docker build -t scf-http-server:latest .
   
   # 推送到腾讯云容器镜像服务
   docker tag scf-http-server:latest ccr.ccs.tencentyun.com/your-namespace/scf-http-server:latest
   docker push ccr.ccs.tencentyun.com/your-namespace/scf-http-server:latest
   ```

2. **创建函数**
   - 登录 [腾讯云SCF控制台](https://console.cloud.tencent.com/scf)
   - 点击"新建函数"
   - 选择"自定义镜像"
   - 填写配置：
     * 函数名称: `http-server`
     * 镜像地址: `ccr.ccs.tencentyun.com/your-namespace/scf-http-server:latest`
     * 监听端口: `9000`
     * 内存: `512MB`
     * 超时时间: `30秒`

3. **配置触发器**
   - 在函数详情页，点击"触发器管理"
   - 创建"API Gateway"触发器
   - 选择或创建API服务
   - 发布到生产环境

4. **测试函数**
   - 获取API Gateway提供的访问地址
   - 访问 `https://your-api-gateway-url/health`

#### 方式二：使用CLI（推荐有经验用户）

```bash
# 1. 安装腾讯云CLI
pip install tencentcloud-cli

# 2. 配置凭证
tccli configure

# 3. 创建函数
tccli scf CreateFunction \
  --FunctionName http-server \
  --CodeType Image \
  --ImageConfig '{"ImageType":"personal","ImageUri":"ccr.ccs.tencentyun.com/your-namespace/scf-http-server:latest"}' \
  --Handler "not_need_in_custom_image" \
  --Runtime "CustomImage" \
  --Timeout 30 \
  --MemorySize 512 \
  --Environment '{"Variables":{}}'

# 4. 查看函数信息
tccli scf GetFunction --FunctionName http-server
```

## 常用命令速查

### Docker命令

```bash
# 构建镜像
docker build -t scf-http-server:latest .

# 运行容器
docker run -d -p 9000:9000 scf-http-server:latest

# 查看运行中的容器
docker ps

# 查看日志
docker logs <container-id>

# 停止容器
docker stop <container-id>

# 删除容器
docker rm <container-id>

# 删除镜像
docker rmi scf-http-server:latest
```

### API测试命令

```bash
# 健康检查
curl http://localhost:9000/health

# 获取服务信息
curl http://localhost:9000/info

# 测试GET请求
curl http://localhost:9000/echo?key=value

# 测试POST请求（JSON）
curl -X POST http://localhost:9000/json \
  -H "Content-Type: application/json" \
  -d '{"name":"test","value":123}'

# 测试POST请求（表单）
curl -X POST http://localhost:9000/form \
  -d "username=admin&password=123456"

# 查看系统信息
curl http://localhost:9000/system

# 测试错误响应
curl http://localhost:9000/error/404
```

### Python开发命令

```bash
# 安装依赖
pip install -r requirements.txt

# 运行开发服务器
python app.py

# 或使用gunicorn（生产模式）
gunicorn --bind 0.0.0.0:9000 --workers 1 app:app
```

## 常见问题

### 1. Docker构建失败：镜像下载超时

**解决方案**：使用其他镜像源

```bash
# 使用阿里云镜像源（默认）
docker build -t scf-http-server:latest .

# 使用中科大镜像源
docker build --build-arg PYTHON_IMAGE=docker.mirrors.ustc.edu.cn/library/python:3.11-alpine -t scf-http-server:latest .

# 或配置Docker镜像加速器
./setup-docker-mirror.sh
```

### 2. 端口被占用

**解决方案**：更换端口或停止占用的进程

```bash
# 使用其他端口
docker run -d -p 8000:9000 scf-http-server:latest

# 查看端口占用
lsof -i :9000  # macOS/Linux
netstat -ano | findstr :9000  # Windows

# 停止占用端口的进程
kill -9 <PID>
```

### 3. 如何查看容器日志？

```bash
# 实时查看日志
docker logs -f <container-id>

# 查看最后100行日志
docker logs --tail 100 <container-id>
```

### 4. 如何进入容器调试？

```bash
# 进入运行中的容器
docker exec -it <container-id> /bin/sh

# 查看文件结构
ls -la

# 查看环境变量
env

# 退出容器
exit
```

### 5. 函数启动超时怎么办？

**解决方案**：
1. 检查依赖是否过多
2. 使用更轻量的基础镜像（如alpine）
3. 增加函数超时时间设置
4. 检查网络连接

### 6. 如何自定义环境变量？

**本地开发**：
```bash
# 启动时设置
PORT=8000 python app.py

# 或在代码中读取
os.environ.get('MY_VAR', 'default_value')
```

**Docker运行**：
```bash
docker run -d -p 9000:9000 \
  -e MY_VAR=my_value \
  -e DEBUG=true \
  scf-http-server:latest
```

**SCF部署**：
在控制台的"环境变量"配置中添加

### 7. 如何更新已部署的函数？

```bash
# 1. 重新构建镜像
docker build -t scf-http-server:latest .

# 2. 推送新镜像
docker push ccr.ccs.tencentyun.com/your-namespace/scf-http-server:latest

# 3. 更新函数代码（使用CLI）
tccli scf UpdateFunctionCode \
  --FunctionName http-server \
  --CodeType Image \
  --ImageUri "ccr.ccs.tencentyun.com/your-namespace/scf-http-server:latest"

# 或在控制台点击"更新函数代码"
```

## 下一步

- 📖 阅读完整 [README.md](README.md) 了解更多
- 🔌 查看 [API.md](API.md) 了解所有接口
- 🧪 运行 `./test_api.sh` 测试所有接口
- ☁️ 部署到 [腾讯云SCF](https://console.cloud.tencent.com/scf)
- 💡 根据需求修改 `app.py` 添加自定义逻辑

## 获取帮助

- 腾讯云SCF文档: https://cloud.tencent.com/document/product/583
- Flask文档: https://flask.palletsprojects.com/
- Gunicorn文档: https://gunicorn.org/
- Docker文档: https://docs.docker.com/

