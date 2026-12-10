## Jenkins 配置步骤（按面板操作）- 非 Docker 部署方案

### 第一步：安装必要插件

1. 进入：系统管理 → 插件管理
2. 切换到“可选插件”标签
3. 搜索并安装：
   - Pipeline（已安装）
   - NodeJS Plugin（用于 Web 构建）
   - SSH Pipeline Steps（可选，如需 SSH）
4. 安装后重启 Jenkins（如提示）

### 第二步：配置全局工具

进入：系统管理 → 全局工具配置

#### 2.1 配置 Node.js（用于 Web 构建）

- NodeJS 安装：选择“自动安装”
  - 名称：`NodeJS-16`
  - 版本：选择 `16.x`（与 package.json 中的 engines 一致）
  - 全局 npm 包：勾选并添加 `yarn`

或手动配置（如果服务器已安装 Node.js）：

- 名称：`NodeJS-16`
- NodeJS 安装目录：`/usr/bin/node`（或执行 `which node` 获取）

### 第三步：服务器环境准备（在服务器上执行）

在部署前，需要在服务器上安装和配置运行环境：

```bash
# === 1. 更新系统 ===
sudo apt update && sudo apt upgrade -y

# === 2. 安装 PostgreSQL ===
sudo apt install -y postgresql postgresql-contrib

# 启动 PostgreSQL
sudo systemctl start postgresql
sudo systemctl enable postgresql

# 创建数据库和用户（根据 .env 配置修改）
sudo -u postgres psql <<EOF
CREATE DATABASE your_db_name;
CREATE USER your_db_user WITH PASSWORD 'your_db_password';
ALTER ROLE your_db_user SET client_encoding TO 'utf8';
ALTER ROLE your_db_user SET default_transaction_isolation TO 'read committed';
ALTER ROLE your_db_user SET timezone TO 'UTC';
GRANT ALL PRIVILEGES ON DATABASE your_db_name TO your_db_user;
\q
EOF

# === 3. 安装 Python 3.10 ===
sudo apt install -y python3.10 python3.10-venv python3-pip python3.10-dev

# === 4. 安装 uv 包管理器 ===
curl -LsSf https://astral.sh/uv/install.sh | sh
source $HOME/.cargo/env  # 如果使用 bash
# 或者添加到 PATH
export PATH="$HOME/.cargo/bin:$PATH"

# === 5. 安装 Nginx（用于 Web 部署）===
sudo apt install -y nginx

# === 6. 创建项目目录 ===
sudo mkdir -p /root/finance/api
sudo mkdir -p /root/finance/web
sudo chown -R $USER:$USER /root/finance
```

### 第四步：配置 systemd 服务（API 服务）

创建 systemd 服务文件来管理 API 服务：

```bash
# 创建 systemd 服务文件
sudo tee /etc/systemd/system/finance-api.service <<EOF
[Unit]
Description=Finance API Service
After=network.target postgresql.service

[Service]
Type=simple
User=root
WorkingDirectory=/root/finance/api/backend
Environment="PATH=/root/.cargo/bin:/usr/local/bin:/usr/bin:/bin"
ExecStart=/root/.cargo/bin/uv run fastapi run --workers 4 app/main.py
Restart=always
RestartSec=10
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
EOF

# 重新加载 systemd
sudo systemctl daemon-reload

# 启用服务（开机自启）
sudo systemctl enable finance-api.service
```

### 第五步：配置 Nginx（Web 项目）

创建 Nginx 配置文件：

```bash
# 创建 Nginx 配置
sudo tee /etc/nginx/sites-available/finance-web <<EOF
server {
    listen 80;
    server_name 192.168.31.150;  # 或您的域名
    
    root /var/www/finance-web;
    index index.html;
    
    # 前端路由支持（React Router）
    location / {
        try_files \$uri \$uri/ /index.html;
    }
    
    # 静态资源缓存
    location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg|woff|woff2|ttf|eot)\$ {
        expires 1y;
        add_header Cache-Control "public, immutable";
    }
    
    # API 代理
    location /api {
        proxy_pass http://localhost:8000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host \$host;
        proxy_cache_bypass \$http_upgrade;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
    }
    
    # 错误页面
    error_page 404 /index.html;
}
EOF

# 启用配置
sudo ln -s /etc/nginx/sites-available/finance-web /etc/nginx/sites-enabled/

# 测试配置
sudo nginx -t

# 重启 Nginx
sudo systemctl restart nginx
```

### 第六步：创建 API 部署任务

1. 回到 Jenkins 首页
2. 点击“新建任务”（或“New Item”）
3. 任务配置：
   - 任务名称：`finance-api-deploy`
   - 选择：`流水线`（Pipeline）
   - 点击“确定”
4. 配置 Pipeline：
   - 在 Pipeline 配置区域，选择“Pipeline script”
   - 将以下脚本粘贴到“脚本”框中：

```groovy
pipeline {
    agent any
    
    environment {
        PROJECT_PATH = '/root/finance/api/backend'
        VENV_PATH = '/root/finance/api/backend/.venv'
        SERVICE_NAME = 'finance-api'
        BUILD_TAG = "${env.BUILD_NUMBER}-${env.BUILD_ID}"
    }
    
    stages {
        stage('准备环境') {
            steps {
                script {
                    echo "=========================================="
                    echo "开始部署 API 项目（非 Docker 方式）"
                    echo "构建号: ${env.BUILD_NUMBER}"
                    echo "项目路径: ${PROJECT_PATH}"
                    echo "=========================================="
                }
            }
        }
        
        stage('检查环境') {
            steps {
                script {
                    sh '''
                        echo "检查 Python 环境..."
                        python3.10 --version
                        which uv || echo "uv 未在 PATH 中，使用完整路径"
                    '''
                }
            }
        }
        
        stage('进入项目目录') {
            steps {
                script {
                    sh """
                        echo "进入项目目录: ${PROJECT_PATH}"
                        cd ${PROJECT_PATH} || exit 1
                        pwd
                        ls -la
                    """
                }
            }
        }
        
        stage('检查环境变量文件') {
            steps {
                script {
                    sh """
                        cd ${PROJECT_PATH}/..
                        if [ ! -f .env ]; then
                            echo "警告: .env 文件不存在，请确保环境变量已配置"
                        else
                            echo ".env 文件存在"
                        fi
                    """
                }
            }
        }
        
        stage('安装依赖') {
            steps {
                script {
                    sh """
                        cd ${PROJECT_PATH}
                        echo "安装项目依赖..."
                        # 使用 uv 安装依赖
                        /root/.cargo/bin/uv sync || uv sync
                        echo "依赖安装完成"
                    """
                }
            }
        }
        
        stage('数据库迁移') {
            steps {
                script {
                    sh """
                        cd ${PROJECT_PATH}
                        echo "运行数据库迁移..."
                        # 运行 prestart 脚本
                        /root/.cargo/bin/uv run python app/backend_pre_start.py || uv run python app/backend_pre_start.py
                        /root/.cargo/bin/uv run alembic upgrade head || uv run alembic upgrade head
                        echo "数据库迁移完成"
                    """
                }
            }
        }
        
        stage('停止旧服务') {
            steps {
                script {
                    sh """
                        echo "停止旧服务..."
                        sudo systemctl stop ${SERVICE_NAME} || true
                        # 等待服务完全停止
                        sleep 3
                    """
                }
            }
        }
        
        stage('启动服务') {
            steps {
                script {
                    sh """
                        echo "启动服务..."
                        sudo systemctl start ${SERVICE_NAME}
                        echo "等待服务启动..."
                        sleep 5
                        
                        # 检查服务状态
                        sudo systemctl status ${SERVICE_NAME} --no-pager || true
                    """
                }
            }
        }
        
        stage('健康检查') {
            steps {
                script {
                    sh """
                        echo "等待服务完全启动..."
                        sleep 10
                        
                        echo "检查服务健康状态..."
                        max_attempts=30
                        attempt=0
                        
                        while [ \$attempt -lt \$max_attempts ]; do
                            if curl -f http://localhost:8000/api/v1/utils/health-check/ 2>/dev/null; then
                                echo "✓ 服务健康检查通过"
                                exit 0
                            fi
                            attempt=\$((attempt + 1))
                            echo "等待服务启动... (\$attempt/\$max_attempts)"
                            sleep 2
                        done
                        
                        echo "✗ 服务健康检查失败"
                        # 查看服务日志
                        sudo journalctl -u ${SERVICE_NAME} --no-pager -n 50
                        exit 1
                    """
                }
            }
        }
    }
    
    post {
        success {
            echo "=========================================="
            echo "✓ API 部署成功！"
            echo "构建号: ${env.BUILD_NUMBER}"
            echo "服务状态: sudo systemctl status ${SERVICE_NAME}"
            echo "=========================================="
        }
        failure {
            echo "=========================================="
            echo "✗ API 部署失败！"
            echo "请查看日志排查问题"
            echo "查看服务日志: sudo journalctl -u ${SERVICE_NAME} -n 100"
            echo "=========================================="
        }
        always {
            script {
                sh """
                    echo "清理临时文件..."
                """
            }
        }
    }
}
```

5. 点击“保存”

### 第七步：创建 Web 部署任务

1. 回到 Jenkins 首页
2. 点击“新建任务”
3. 任务配置：
   - 任务名称：`finance-web-deploy`
   - 选择：`流水线`（Pipeline）
   - 点击“确定”
4. 配置 Pipeline：
   - 选择“Pipeline script”
   - 将以下脚本粘贴到“脚本”框中：

```groovy
pipeline {
    agent any
    
    tools {
        nodejs 'NodeJS-16'  // 使用全局工具配置中的 NodeJS 名称
    }
    
    environment {
        PROJECT_PATH = '/root/finance/web'
        BUILD_DIR = '${PROJECT_PATH}/build'
        NGINX_DIR = '/var/www/finance-web'
        BUILD_TAG = "${env.BUILD_NUMBER}-${env.BUILD_ID}"
    }
    
    stages {
        stage('准备环境') {
            steps {
                script {
                    echo "=========================================="
                    echo "开始部署 Web 项目"
                    echo "构建号: ${env.BUILD_NUMBER}"
                    echo "项目路径: ${PROJECT_PATH}"
                    echo "=========================================="
                }
            }
        }
        
        stage('检查环境') {
            steps {
                script {
                    sh '''
                        echo "检查 Node.js 环境..."
                        node --version
                        npm --version
                        yarn --version || echo "Yarn 未安装，将使用 npm"
                    '''
                }
            }
        }
        
        stage('进入项目目录') {
            steps {
                script {
                    sh """
                        echo "进入项目目录: ${PROJECT_PATH}"
                        cd ${PROJECT_PATH} || exit 1
                        pwd
                        ls -la
                    """
                }
            }
        }
        
        stage('安装依赖') {
            steps {
                script {
                    sh """
                        cd ${PROJECT_PATH}
                        echo "安装项目依赖..."
                        yarn install --frozen-lockfile || npm ci
                        echo "依赖安装完成"
                    """
                }
            }
        }
        
        stage('构建项目') {
            steps {
                script {
                    sh """
                        cd ${PROJECT_PATH}
                        echo "构建 React 项目..."
                        yarn build || npm run build
                        echo "项目构建完成"
                        
                        # 检查构建输出
                        if [ ! -d "${BUILD_DIR}" ]; then
                            echo "错误: 构建目录不存在"
                            exit 1
                        fi
                        
                        echo "构建文件列表:"
                        ls -la ${BUILD_DIR} | head -20
                    """
                }
            }
        }
        
        stage('备份旧版本') {
            steps {
                script {
                    sh """
                        if [ -d "${NGINX_DIR}" ] && [ "\$(ls -A ${NGINX_DIR})" ]; then
                            echo "备份旧版本..."
                            sudo cp -r ${NGINX_DIR} ${NGINX_DIR}.backup.\$(date +%Y%m%d_%H%M%S) || true
                            echo "备份完成"
                        else
                            echo "无需备份（目录不存在或为空）"
                        fi
                    """
                }
            }
        }
        
        stage('部署到 Nginx') {
            steps {
                script {
                    sh """
                        echo "准备部署到 Nginx..."
                        
                        # 创建 Nginx 目录
                        sudo mkdir -p ${NGINX_DIR} || true
                        
                        # 复制构建文件
                        echo "复制构建文件到 ${NGINX_DIR}..."
                        sudo cp -r ${BUILD_DIR}/* ${NGINX_DIR}/ || exit 1
                        
                        # 设置权限
                        echo "设置文件权限..."
                        sudo chown -R www-data:www-data ${NGINX_DIR} || true
                        sudo chmod -R 755 ${NGINX_DIR} || true
                        
                        echo "文件部署完成"
                    """
                }
            }
        }
        
        stage('重启 Nginx') {
            steps {
                script {
                    sh """
                        echo "重启 Nginx 服务..."
                        sudo systemctl reload nginx || sudo systemctl restart nginx || true
                        echo "Nginx 重启完成"
                        
                        # 检查 Nginx 状态
                        sudo systemctl status nginx --no-pager || true
                    """
                }
            }
        }
        
        stage('健康检查') {
            steps {
                script {
                    sh """
                        echo "等待 Nginx 启动..."
                        sleep 3
                        
                        echo "检查部署状态..."
                        if curl -f http://localhost/ 2>/dev/null; then
                            echo "✓ Web 部署成功，服务可访问"
                        else
                            echo "警告: 无法访问 http://localhost/，请检查 Nginx 配置"
                        fi
                    """
                }
            }
        }
    }
    
    post {
        success {
            echo "=========================================="
            echo "✓ Web 部署成功！"
            echo "构建号: ${env.BUILD_NUMBER}"
            echo "访问地址: http://192.168.31.150/"
            echo "=========================================="
        }
        failure {
            echo "=========================================="
            echo "✗ Web 部署失败！"
            echo "请查看日志排查问题"
            echo "=========================================="
        }
        always {
            script {
                sh """
                    echo "清理临时文件..."
                    # 可选：清理 node_modules 以节省空间
                    # cd ${PROJECT_PATH} && rm -rf node_modules || true
                """
            }
        }
    }
}
```

5. 点击“保存”

### 第八步：配置 Jenkins 用户权限（重要）

由于 Pipeline 需要执行系统命令，需要配置权限：

在服务器上执行：

```bash
# 配置 sudo 免密（允许 Jenkins 用户执行系统命令）
sudo visudo

# 添加以下行（允许 Jenkins 用户执行 systemctl 和 nginx 命令）
jenkins ALL=(ALL) NOPASSWD: /bin/systemctl, /usr/sbin/nginx, /usr/bin/systemctl
```

或者，如果 Jenkins 以 root 用户运行（Docker 容器），则不需要配置 sudo。

### 第九步：测试任务

1. 回到 Jenkins 首页
2. 找到创建的任务（`finance-api-deploy` 或 `finance-web-deploy`）
3. 点击任务名称进入任务页面
4. 点击左侧“立即构建”（Build Now）
5. 查看构建进度和日志

### 注意事项

1. **路径配置**：确保服务器上 `/root/finance/api` 和 `/root/finance/web` 目录存在且包含项目代码
2. **环境变量**：API 项目需要在 `/root/finance/api/.env` 配置环境变量
3. **数据库**：确保 PostgreSQL 已安装并运行，数据库已创建
4. **uv 路径**：如果 uv 不在 PATH 中，Pipeline 中需要使用完整路径 `/root/.cargo/bin/uv`
5. **权限问题**：如遇到权限错误，检查 Jenkins 用户的系统命令权限
6. **服务管理**：使用 `sudo systemctl status finance-api` 查看 API 服务状态
7. **日志查看**：使用 `sudo journalctl -u finance-api -f` 查看 API 服务日志

### 常用命令

```bash
# 查看 API 服务状态
sudo systemctl status finance-api

# 查看 API 服务日志
sudo journalctl -u finance-api -n 100 -f

# 重启 API 服务
sudo systemctl restart finance-api

# 查看 Nginx 状态
sudo systemctl status nginx

# 测试 Nginx 配置
sudo nginx -t
```

### 故障排查

如果部署失败：

1. **检查服务状态**：`sudo systemctl status finance-api`
2. **查看服务日志**：`sudo journalctl -u finance-api -n 100`
3. **检查端口占用**：`sudo ss -tuln | grep 8000`
4. **检查环境变量**：确认 `.env` 文件配置正确
5. **检查数据库连接**：确认 PostgreSQL 运行正常
