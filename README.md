# 腾讯云SCF HTTP Server 云函数

这是一个符合腾讯云Serverless Cloud Function (SCF)镜像部署要求的Python HTTP服务器。

## 功能特性

- ✅ 监听 `0.0.0.0:9000` 端口
- ✅ 使用gunicorn确保快速启动（30秒内）
- ✅ 符合SCF镜像部署规范
- ✅ 提供丰富的API接口（15+个接口）
- ✅ 支持JSON、表单、文件上传等多种数据格式
- ✅ 完善的日志和错误处理
- ✅ 提供完整的测试脚本和文档

## 快速开始

```bash
# 1. 构建Docker镜像
docker build -t scf-http-server:latest .

# 2. 运行容器
docker run -d -p 9000:9000 scf-http-server:latest

# 3. 测试接口
curl http://localhost:9000/health

# 4. 运行完整测试
chmod +x test_api.sh && ./test_api.sh
```

📖 详细说明请查看 [快速开始指南](QUICKSTART.md) | [API文档](API.md)

## 项目结构

```
.
├── app.py                      # Flask应用主文件（包含丰富的API接口）
├── requirements.txt            # Python依赖
├── Dockerfile                  # Docker镜像构建文件
├── README.md                   # 项目说明文档
├── QUICKSTART.md              # 快速开始指南
├── API.md                      # API接口详细文档
├── build.sh                    # 构建脚本
├── test-build.sh              # 构建测试脚本
├── test_api.sh                # API接口测试脚本
├── setup-docker-mirror.sh     # Docker镜像加速器配置脚本
├── .dockerignore              # Docker构建忽略文件
└── .gitignore                 # Git忽略文件
```

## 本地测试

### 1. 安装依赖

```bash
pip install -r requirements.txt
```

### 2. 运行应用

**方式一：直接运行（开发环境）**
```bash
python app.py
```

**方式二：使用gunicorn（生产环境）**
```bash
gunicorn --bind 0.0.0.0:9000 --workers 1 app:app
```

### 3. 测试接口

```bash
# 访问根路径
curl http://localhost:9000/

# 健康检查
curl http://localhost:9000/health

# POST请求测试
curl -X POST http://localhost:9000/echo -H "Content-Type: application/json" -d '{"test": "data"}'
```

## 部署到腾讯云SCF

### 前置准备

1. **安装腾讯云CLI工具**
   ```bash
   pip install tencentcloud-cli
   ```

2. **配置腾讯云凭证**
   ```bash
   tccli configure
   # 输入 SecretId、SecretKey、地域等信息
   ```

### 方式一：使用Docker镜像部署（推荐）

#### 1. 构建Docker镜像

#### 构建Docker镜像

**快速测试构建（推荐）**

```bash
# 运行测试脚本，会自动构建并验证服务是否正常
chmod +x test-build.sh
./test-build.sh
```

**手动构建**

```bash
# 直接构建（默认使用阿里云镜像源，国内访问稳定）
docker build -t scf-http-server:latest .

# 如果阿里云镜像源无法访问，可以使用以下备选方案：
# 使用官方镜像（需要配置Docker镜像加速器）
docker build --build-arg PYTHON_IMAGE=python:3.11-slim -t scf-http-server:latest .

# 使用中科大镜像源
docker build --build-arg PYTHON_IMAGE=docker.mirrors.ustc.edu.cn/library/python:3.11-slim -t scf-http-server:latest .

# 或者使用构建脚本
chmod +x build.sh
./build.sh              # 使用默认镜像源（阿里云）
./build.sh --use-mirror # 使用官方镜像（需要加速器）
```

#### 2. 推送到腾讯云容器镜像服务

```bash
# 登录腾讯云容器镜像服务（替换为您的镜像仓库地址）
docker tag scf-http-server:latest ccr.ccs.tencentyun.com/your-namespace/scf-http-server:latest
docker push ccr.ccs.tencentyun.com/your-namespace/scf-http-server:latest
```

#### 3. 创建SCF函数

使用腾讯云控制台或CLI创建函数：

**使用控制台：**
1. 登录[腾讯云SCF控制台](https://console.cloud.tencent.com/scf)
2. 点击"新建函数"
3. 选择"自定义镜像"
4. 配置如下：
   - **函数名称**: `http-server`
   - **镜像地址**: `ccr.ccs.tencentyun.com/your-namespace/scf-http-server:latest`
   - **启动命令**: 已在Dockerfile中配置，无需填写
   - **监听端口**: `9000`
   - **内存**: `512MB`（根据需求调整）
   - **超时时间**: `30秒`（或更长）

**使用CLI：**
```bash
tccli scf CreateFunction \
  --FunctionName http-server \
  --CodeType Image \
  --ImageConfig '{"ImageType":"personal","ImageUri":"ccr.ccs.tencentyun.com/your-namespace/scf-http-server:latest"}' \
  --Handler "not_need_in_custom_image" \
  --Runtime "CustomImage" \
  --Timeout 30 \
  --MemorySize 512 \
  --Environment '{"Variables":{}}'
```

#### 4. 配置函数触发器

在SCF控制台为函数配置API Gateway触发器，以便通过HTTP访问：

1. 进入函数详情页
2. 点击"触发器管理"
3. 创建触发器：
   - **触发方式**: API Gateway
   - **API服务**: 选择或创建API服务
   - **请求方法**: GET, POST
   - **发布环境**: 发布

#### 5. 测试函数

获取API Gateway提供的访问地址，进行测试：

```bash
# 替换为实际的API Gateway地址
curl https://your-api-gateway-url/scf/http-server/health
```

### 方式二：使用zip包部署（如果支持）

如果您的SCF环境支持Python运行时，也可以使用zip包部署：

```bash
# 打包代码
zip -r function.zip app.py requirements.txt

# 使用CLI部署（需要配置requirements.txt中的依赖）
tccli scf CreateFunction \
  --FunctionName http-server \
  --Runtime Python3.11 \
  --Handler app.handler \
  --Code ZipFile=function.zip \
  --Timeout 30 \
  --MemorySize 512
```

**注意**: 这种方式需要在`app.py`中添加`handler`函数来适配SCF事件触发模式，不适合HTTP Server模式。

### 重要配置说明

1. **监听地址**: 必须监听 `0.0.0.0:9000` 或 `*:9000`，不能使用 `127.0.0.1` 或 `localhost`

2. **启动时间**: 使用gunicorn可以确保在30秒内启动完毕。如需进一步优化：
   - 减少不必要的依赖
   - 使用更轻量的基础镜像（如`python:3.11-alpine`）
   - 预编译Python字节码

3. **环境变量**: 可通过SCF控制台配置环境变量，在代码中使用`os.environ.get()`获取

4. **日志**: 应用日志会自动输出到SCF日志系统，使用`logging`模块即可

5. **超时设置**: 建议设置函数超时时间大于30秒，以应对冷启动场景

## API接口说明

本项目提供了丰富的API接口，方便测试和使用：

### 基础接口
- `GET /` - 服务信息，返回版本和可用接口列表
- `GET /health` - 健康检查接口
- `GET /info` - 服务详细信息（Python版本、平台、进程ID等）

### 调试接口
- `GET|POST|PUT|DELETE /echo` - 回显接口，返回完整的请求信息
- `GET /headers` - 查看请求头信息
- `GET /env?filter=xxx` - 查看环境变量（敏感信息已隐藏）
- `GET /time` - 获取服务器时间（多种格式）
- `GET /system` - 获取系统和进程信息

### 数据处理接口
- `POST /json` - 处理JSON格式的POST请求
- `POST /form` - 处理表单格式的POST请求
- `POST /upload` - 文件上传接口

### 测试接口
- `GET /error/<code>` - 测试错误响应（如 /error/404, /error/500）
- `GET /sleep/<seconds>` - 测试延迟响应（1-10秒）

### 快速测试

```bash
# 启动服务后运行测试脚本
chmod +x test_api.sh
./test_api.sh

# 查看详细响应
VERBOSE=1 ./test_api.sh

# 测试云函数地址
BASE_URL=https://your-scf-url ./test_api.sh
```

详细的API文档请查看 [API.md](API.md)

## 常见问题

**Q: 函数启动超时怎么办？**  
A: 检查依赖是否过多，考虑使用更轻量的基础镜像，或增加函数超时时间。

**Q: 如何查看函数日志？**  
A: 在SCF控制台的"日志查询"中查看，或使用CLI命令：`tccli scf GetFunctionLogs`

**Q: 如何处理HTTPS？**  
A: SCF通过API Gateway提供HTTPS支持，函数内部使用HTTP即可。

## 参考文档

- [腾讯云SCF文档](https://cloud.tencent.com/document/product/583)
- [SCF镜像部署说明](https://cloud.tencent.com/document/product/583/56051)
- [Flask文档](https://flask.palletsprojects.com/)
- [Gunicorn文档](https://gunicorn.org/)

# scf-agent
