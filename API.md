# SCF HTTP Server API 文档

## 基础信息

- 基础URL: `http://localhost:9000`（本地测试）或云函数访问地址
- 所有响应均为JSON格式
- 所有响应包含 `timestamp` 字段

## API 接口列表

### 1. 根路径 - 服务信息

**接口**: `GET /`

**描述**: 获取服务基本信息和可用接口列表

**响应示例**:
```json
{
  "message": "Hello from Tencent Cloud SCF!",
  "service": "scf-http-server",
  "version": "1.0.0",
  "timestamp": "2025-12-28T10:30:00",
  "endpoints": {
    "health": "/health",
    "info": "/info",
    "echo": "/echo",
    "env": "/env",
    "headers": "/headers",
    "time": "/time",
    "system": "/system"
  }
}
```

**测试命令**:
```bash
curl http://localhost:9000/
```

---

### 2. 健康检查

**接口**: `GET /health`

**描述**: 健康检查接口，用于监控服务状态

**响应示例**:
```json
{
  "status": "healthy",
  "service": "scf-http-server",
  "timestamp": "2025-12-28T10:30:00"
}
```

**测试命令**:
```bash
curl http://localhost:9000/health
```

---

### 3. 服务信息

**接口**: `GET /info`

**描述**: 获取详细的服务运行信息

**响应示例**:
```json
{
  "service": "scf-http-server",
  "python_version": "3.11.0",
  "platform": "Linux-5.10.0-alpine",
  "cwd": "/var/user",
  "pid": 1,
  "timestamp": "2025-12-28T10:30:00"
}
```

**测试命令**:
```bash
curl http://localhost:9000/info
```

---

### 4. 回显接口

**接口**: `GET|POST|PUT|DELETE /echo`

**描述**: 返回请求的所有信息，用于调试

**请求参数**: 任意参数、请求体

**响应示例**:
```json
{
  "method": "POST",
  "path": "/echo",
  "url": "http://localhost:9000/echo?key=value",
  "args": {
    "key": "value"
  },
  "data": {
    "name": "test"
  },
  "headers": {
    "Content-Type": "application/json"
  },
  "remote_addr": "127.0.0.1",
  "timestamp": "2025-12-28T10:30:00"
}
```

**测试命令**:
```bash
# GET请求
curl http://localhost:9000/echo?key=value

# POST请求
curl -X POST http://localhost:9000/echo \
  -H "Content-Type: application/json" \
  -d '{"name": "test", "value": 123}'
```

---

### 5. 环境变量

**接口**: `GET /env`

**描述**: 获取环境变量列表（敏感信息会被隐藏）

**查询参数**:
- `filter` (可选): 过滤环境变量名称

**响应示例**:
```json
{
  "environment": {
    "PATH": "/usr/local/bin:/usr/bin",
    "HOME": "/root",
    "SECRET_KEY": "***HIDDEN***"
  },
  "count": 3,
  "timestamp": "2025-12-28T10:30:00"
}
```

**测试命令**:
```bash
# 获取所有环境变量
curl http://localhost:9000/env

# 过滤包含"PATH"的环境变量
curl http://localhost:9000/env?filter=PATH
```

---

### 6. 请求头信息

**接口**: `GET /headers`

**描述**: 获取当前请求的所有请求头

**响应示例**:
```json
{
  "headers": {
    "Host": "localhost:9000",
    "User-Agent": "curl/7.64.1",
    "Accept": "*/*"
  },
  "user_agent": "curl/7.64.1",
  "content_type": null,
  "timestamp": "2025-12-28T10:30:00"
}
```

**测试命令**:
```bash
curl http://localhost:9000/headers
```

---

### 7. 时间信息

**接口**: `GET /time`

**描述**: 获取服务器当前时间（多种格式）

**响应示例**:
```json
{
  "timestamp": 1703752200.0,
  "iso": "2025-12-28T10:30:00",
  "utc": "2025-12-28T02:30:00Z",
  "formatted": "2025-12-28 10:30:00",
  "timezone": ["CST", "CST"]
}
```

**测试命令**:
```bash
curl http://localhost:9000/time
```

---

### 8. 系统信息

**接口**: `GET /system`

**描述**: 获取系统和进程信息

**响应示例**:
```json
{
  "platform": {
    "system": "Linux",
    "release": "5.10.0",
    "version": "#1 SMP",
    "machine": "x86_64",
    "processor": "x86_64",
    "python_version": "3.11.0"
  },
  "process": {
    "pid": 1,
    "cwd": "/var/user",
    "user": "root"
  },
  "timestamp": "2025-12-28T10:30:00"
}
```

**测试命令**:
```bash
curl http://localhost:9000/system
```

---

### 9. JSON处理

**接口**: `POST /json`

**描述**: 处理JSON格式的POST请求

**请求头**: `Content-Type: application/json`

**请求体**: JSON对象

**响应示例**:
```json
{
  "message": "JSON received successfully",
  "received_data": {
    "key": "value"
  },
  "data_type": "dict",
  "timestamp": "2025-12-28T10:30:00"
}
```

**测试命令**:
```bash
curl -X POST http://localhost:9000/json \
  -H "Content-Type: application/json" \
  -d '{
    "name": "测试",
    "age": 25,
    "tags": ["python", "serverless"]
  }'
```

---

### 10. 表单处理

**接口**: `POST /form`

**描述**: 处理表单格式的POST请求

**请求头**: `Content-Type: application/x-www-form-urlencoded`

**响应示例**:
```json
{
  "message": "Form data received successfully",
  "received_data": {
    "username": "test",
    "password": "123456"
  },
  "timestamp": "2025-12-28T10:30:00"
}
```

**测试命令**:
```bash
curl -X POST http://localhost:9000/form \
  -d "username=test&password=123456"
```

---

### 11. 文件上传

**接口**: `POST /upload`

**描述**: 处理文件上传请求

**请求头**: `Content-Type: multipart/form-data`

**响应示例**:
```json
{
  "message": "File received successfully",
  "file_info": {
    "filename": "test.txt",
    "content_type": "text/plain",
    "size": 1024,
    "timestamp": "2025-12-28T10:30:00"
  }
}
```

**测试命令**:
```bash
curl -X POST http://localhost:9000/upload \
  -F "file=@/path/to/file.txt"
```

---

### 12. 错误测试

**接口**: `GET /error/<code>`

**描述**: 返回指定的HTTP错误码，用于测试错误处理

**路径参数**:
- `code`: HTTP状态码（如 400, 404, 500）

**响应示例**:
```json
{
  "error": "Not Found",
  "code": 404,
  "timestamp": "2025-12-28T10:30:00"
}
```

**测试命令**:
```bash
# 测试404错误
curl http://localhost:9000/error/404

# 测试500错误
curl http://localhost:9000/error/500
```

---

### 13. 延迟测试

**接口**: `GET /sleep/<seconds>`

**描述**: 延迟响应，用于测试超时处理（最大10秒）

**路径参数**:
- `seconds`: 延迟秒数（1-10）

**响应示例**:
```json
{
  "message": "Slept for 3 seconds",
  "timestamp": "2025-12-28T10:30:03"
}
```

**测试命令**:
```bash
# 延迟3秒
curl http://localhost:9000/sleep/3
```

---

## 错误处理

### 404 Not Found

当访问不存在的路径时返回：

```json
{
  "error": "Not Found",
  "message": "The requested URL was not found on the server",
  "path": "/nonexistent",
  "timestamp": "2025-12-28T10:30:00"
}
```

### 500 Internal Server Error

当服务器内部错误时返回：

```json
{
  "error": "Internal Server Error",
  "message": "An internal error occurred",
  "timestamp": "2025-12-28T10:30:00"
}
```

---

## 完整测试脚本

将以下内容保存为 `test_api.sh` 并运行：

```bash
#!/bin/bash

BASE_URL="http://localhost:9000"

echo "=== 测试根路径 ==="
curl -s $BASE_URL/ | jq

echo -e "\n=== 测试健康检查 ==="
curl -s $BASE_URL/health | jq

echo -e "\n=== 测试服务信息 ==="
curl -s $BASE_URL/info | jq

echo -e "\n=== 测试回显（GET） ==="
curl -s "$BASE_URL/echo?key=value&name=test" | jq

echo -e "\n=== 测试回显（POST） ==="
curl -s -X POST $BASE_URL/echo \
  -H "Content-Type: application/json" \
  -d '{"name":"test","value":123}' | jq

echo -e "\n=== 测试时间接口 ==="
curl -s $BASE_URL/time | jq

echo -e "\n=== 测试系统信息 ==="
curl -s $BASE_URL/system | jq

echo -e "\n=== 测试JSON处理 ==="
curl -s -X POST $BASE_URL/json \
  -H "Content-Type: application/json" \
  -d '{"action":"test","data":{"key":"value"}}' | jq

echo -e "\n=== 测试表单处理 ==="
curl -s -X POST $BASE_URL/form \
  -d "username=admin&email=admin@example.com" | jq

echo -e "\n=== 测试404错误 ==="
curl -s $BASE_URL/error/404 | jq

echo -e "\n=== 完成 ==="
```

运行测试：
```bash
chmod +x test_api.sh
./test_api.sh
```

