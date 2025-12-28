#!/bin/bash
# API接口测试脚本

set -e

# 配置
BASE_URL="${BASE_URL:-http://localhost:9000}"
VERBOSE="${VERBOSE:-0}"

# 颜色输出
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# 打印函数
print_header() {
    echo -e "\n${GREEN}=== $1 ===${NC}"
}

print_test() {
    echo -e "${YELLOW}测试: $1${NC}"
}

print_error() {
    echo -e "${RED}错误: $1${NC}"
}

# 检查服务是否运行
check_service() {
    print_header "检查服务状态"
    if curl -s --connect-timeout 3 $BASE_URL/health > /dev/null 2>&1; then
        echo "✅ 服务运行正常"
        return 0
    else
        print_error "服务未运行或无法访问"
        echo "请确保服务已启动: docker run -p 9000:9000 scf-http-server:latest"
        exit 1
    fi
}

# 测试函数
test_endpoint() {
    local name=$1
    local method=$2
    local path=$3
    local data=$4
    local headers=$5
    
    print_test "$name"
    
    if [ "$method" == "GET" ]; then
        if [ "$VERBOSE" == "1" ]; then
            curl -s -X $method "$BASE_URL$path" | jq
        else
            curl -s -X $method "$BASE_URL$path" | jq -c
        fi
    elif [ "$method" == "POST" ]; then
        if [ -n "$headers" ]; then
            if [ "$VERBOSE" == "1" ]; then
                curl -s -X $method "$BASE_URL$path" -H "$headers" -d "$data" | jq
            else
                curl -s -X $method "$BASE_URL$path" -H "$headers" -d "$data" | jq -c
            fi
        else
            if [ "$VERBOSE" == "1" ]; then
                curl -s -X $method "$BASE_URL$path" -d "$data" | jq
            else
                curl -s -X $method "$BASE_URL$path" -d "$data" | jq -c
            fi
        fi
    fi
    
    echo ""
}

# 主测试流程
main() {
    echo "SCF HTTP Server API 测试"
    echo "基础URL: $BASE_URL"
    echo "详细模式: $VERBOSE (设置 VERBOSE=1 查看完整响应)"
    
    # 检查服务
    check_service
    
    # 1. 根路径
    print_header "1. 根路径 - 服务信息"
    test_endpoint "GET /" "GET" "/"
    
    # 2. 健康检查
    print_header "2. 健康检查"
    test_endpoint "GET /health" "GET" "/health"
    
    # 3. 服务信息
    print_header "3. 服务信息"
    test_endpoint "GET /info" "GET" "/info"
    
    # 4. 回显接口 - GET
    print_header "4. 回显接口 - GET"
    test_endpoint "GET /echo?key=value" "GET" "/echo?key=value&name=test"
    
    # 5. 回显接口 - POST
    print_header "5. 回显接口 - POST"
    test_endpoint "POST /echo" "POST" "/echo" '{"name":"test","value":123}' "Content-Type: application/json"
    
    # 6. 环境变量
    print_header "6. 环境变量"
    test_endpoint "GET /env?filter=PATH" "GET" "/env?filter=PATH"
    
    # 7. 请求头
    print_header "7. 请求头信息"
    test_endpoint "GET /headers" "GET" "/headers"
    
    # 8. 时间信息
    print_header "8. 时间信息"
    test_endpoint "GET /time" "GET" "/time"
    
    # 9. 系统信息
    print_header "9. 系统信息"
    test_endpoint "GET /system" "GET" "/system"
    
    # 10. JSON处理
    print_header "10. JSON处理"
    test_endpoint "POST /json" "POST" "/json" '{"action":"test","data":{"key":"value"}}' "Content-Type: application/json"
    
    # 11. 表单处理
    print_header "11. 表单处理"
    test_endpoint "POST /form" "POST" "/form" "username=admin&email=admin@example.com"
    
    # 12. 错误测试
    print_header "12. 错误测试"
    test_endpoint "GET /error/404" "GET" "/error/404"
    test_endpoint "GET /error/500" "GET" "/error/500"
    
    # 13. 延迟测试
    print_header "13. 延迟测试"
    echo "测试3秒延迟..."
    start_time=$(date +%s)
    test_endpoint "GET /sleep/3" "GET" "/sleep/3"
    end_time=$(date +%s)
    duration=$((end_time - start_time))
    echo "实际延迟: ${duration}秒"
    
    # 14. 404测试
    print_header "14. 404错误（访问不存在的路径）"
    test_endpoint "GET /nonexistent" "GET" "/nonexistent"
    
    # 总结
    print_header "测试完成"
    echo "✅ 所有接口测试完成"
    echo ""
    echo "提示："
    echo "  - 设置 VERBOSE=1 查看完整响应: VERBOSE=1 $0"
    echo "  - 指定其他URL: BASE_URL=http://your-server:9000 $0"
    echo "  - 查看API文档: cat API.md"
}

# 检查依赖
if ! command -v curl &> /dev/null; then
    print_error "curl 未安装，请先安装 curl"
    exit 1
fi

if ! command -v jq &> /dev/null; then
    print_error "jq 未安装，请先安装 jq 以格式化JSON输出"
    echo "macOS: brew install jq"
    echo "Linux: sudo apt-get install jq 或 sudo yum install jq"
    exit 1
fi

# 运行测试
main

