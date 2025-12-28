#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
腾讯云SCF HTTP Server
监听 0.0.0.0:9000，符合SCF镜像部署要求
"""

from flask import Flask, request, jsonify
import os
import logging
import json
import time
from datetime import datetime
import platform
import sys

# 配置日志
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s'
)
logger = logging.getLogger(__name__)

# 创建Flask应用
app = Flask(__name__)


@app.route('/', methods=['GET'])
def index():
    """根路径处理器"""
    return jsonify({
        'message': 'Hello from Tencent Cloud SCF!',
        'service': 'scf-http-server',
        'version': '1.0.0',
        'timestamp': datetime.now().isoformat(),
        'endpoints': {
            'health': '/health',
            'info': '/info',
            'echo': '/echo',
            'env': '/env',
            'headers': '/headers',
            'time': '/time',
            'system': '/system',
            'json': '/json (POST)',
            'form': '/form (POST)',
            'upload': '/upload (POST)',
            'error': '/error/code (测试错误)'
        }
    })


@app.route('/health', methods=['GET'])
def health():
    """健康检查接口"""
    return jsonify({
        'status': 'healthy',
        'service': 'scf-http-server',
        'timestamp': datetime.now().isoformat()
    }), 200


@app.route('/info', methods=['GET'])
def info():
    """服务信息接口"""
    return jsonify({
        'service': 'scf-http-server',
        'python_version': sys.version,
        'platform': platform.platform(),
        'cwd': os.getcwd(),
        'pid': os.getpid(),
        'timestamp': datetime.now().isoformat()
    })


@app.route('/echo', methods=['GET', 'POST', 'PUT', 'DELETE'])
def echo():
    """回显接口，返回请求的所有信息"""
    # 获取请求数据
    data = None
    if request.is_json:
        data = request.get_json(silent=True)
    elif request.form:
        data = request.form.to_dict()
    elif request.data:
        data = request.data.decode('utf-8')
    
    return jsonify({
        'method': request.method,
        'path': request.path,
        'url': request.url,
        'args': request.args.to_dict(),
        'data': data,
        'headers': dict(request.headers),
        'remote_addr': request.remote_addr,
        'timestamp': datetime.now().isoformat()
    })


@app.route('/env', methods=['GET'])
def env():
    """环境变量接口"""
    # 可以选择性返回某些环境变量
    env_filter = request.args.get('filter', '')
    env_dict = {}
    
    for key, value in os.environ.items():
        if not env_filter or env_filter.lower() in key.lower():
            # 隐藏敏感信息
            if any(secret in key.upper() for secret in ['PASSWORD', 'SECRET', 'KEY', 'TOKEN']):
                env_dict[key] = '***HIDDEN***'
            else:
                env_dict[key] = value
    
    return jsonify({
        'environment': env_dict,
        'count': len(env_dict),
        'timestamp': datetime.now().isoformat()
    })


@app.route('/headers', methods=['GET'])
def headers():
    """请求头信息接口"""
    return jsonify({
        'headers': dict(request.headers),
        'user_agent': request.headers.get('User-Agent'),
        'content_type': request.headers.get('Content-Type'),
        'timestamp': datetime.now().isoformat()
    })


@app.route('/time', methods=['GET'])
def get_time():
    """时间信息接口"""
    now = datetime.now()
    return jsonify({
        'timestamp': now.timestamp(),
        'iso': now.isoformat(),
        'utc': datetime.utcnow().isoformat() + 'Z',
        'formatted': now.strftime('%Y-%m-%d %H:%M:%S'),
        'timezone': time.tzname
    })


@app.route('/system', methods=['GET'])
def system():
    """系统信息接口"""
    return jsonify({
        'platform': {
            'system': platform.system(),
            'release': platform.release(),
            'version': platform.version(),
            'machine': platform.machine(),
            'processor': platform.processor(),
            'python_version': platform.python_version()
        },
        'process': {
            'pid': os.getpid(),
            'cwd': os.getcwd(),
            'user': os.environ.get('USER', 'unknown')
        },
        'timestamp': datetime.now().isoformat()
    })


@app.route('/json', methods=['POST'])
def handle_json():
    """处理JSON请求"""
    if not request.is_json:
        return jsonify({'error': 'Content-Type must be application/json'}), 400
    
    data = request.get_json()
    logger.info(f"Received JSON data: {data}")
    
    return jsonify({
        'message': 'JSON received successfully',
        'received_data': data,
        'data_type': type(data).__name__,
        'timestamp': datetime.now().isoformat()
    }), 200


@app.route('/form', methods=['POST'])
def handle_form():
    """处理表单请求"""
    form_data = request.form.to_dict()
    logger.info(f"Received form data: {form_data}")
    
    return jsonify({
        'message': 'Form data received successfully',
        'received_data': form_data,
        'timestamp': datetime.now().isoformat()
    }), 200


@app.route('/upload', methods=['POST'])
def upload_file():
    """文件上传接口"""
    if 'file' not in request.files:
        return jsonify({'error': 'No file part in request'}), 400
    
    file = request.files['file']
    if file.filename == '':
        return jsonify({'error': 'No file selected'}), 400
    
    # 获取文件信息（不实际保存）
    file_info = {
        'filename': file.filename,
        'content_type': file.content_type,
        'size': len(file.read()),
        'timestamp': datetime.now().isoformat()
    }
    
    logger.info(f"File upload: {file_info}")
    
    return jsonify({
        'message': 'File received successfully',
        'file_info': file_info
    }), 200


@app.route('/error/<int:code>', methods=['GET'])
def error_test(code):
    """测试错误响应"""
    error_messages = {
        400: 'Bad Request',
        401: 'Unauthorized',
        403: 'Forbidden',
        404: 'Not Found',
        500: 'Internal Server Error',
        502: 'Bad Gateway',
        503: 'Service Unavailable'
    }
    
    message = error_messages.get(code, 'Unknown Error')
    return jsonify({
        'error': message,
        'code': code,
        'timestamp': datetime.now().isoformat()
    }), code


@app.route('/sleep/<int:seconds>', methods=['GET'])
def sleep_test(seconds):
    """测试延迟响应（最多10秒）"""
    seconds = min(seconds, 10)  # 限制最大10秒
    time.sleep(seconds)
    
    return jsonify({
        'message': f'Slept for {seconds} seconds',
        'timestamp': datetime.now().isoformat()
    }), 200


@app.errorhandler(404)
def not_found(error):
    """404错误处理"""
    return jsonify({
        'error': 'Not Found',
        'message': 'The requested URL was not found on the server',
        'path': request.path,
        'timestamp': datetime.now().isoformat()
    }), 404


@app.errorhandler(500)
def internal_error(error):
    """500错误处理"""
    logger.error(f"Internal error: {error}")
    return jsonify({
        'error': 'Internal Server Error',
        'message': 'An internal error occurred',
        'timestamp': datetime.now().isoformat()
    }), 500


if __name__ == '__main__':
    # 获取端口号，默认9000
    port = int(os.environ.get('PORT', 9000))
    host = '0.0.0.0'
    
    logger.info(f'Starting HTTP Server on {host}:{port}')
    
    # 启动服务器
    # 注意：在生产环境使用WSGI服务器，如gunicorn
    app.run(host=host, port=port, debug=False, threaded=True)