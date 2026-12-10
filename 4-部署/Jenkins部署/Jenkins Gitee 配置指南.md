# Jenkins 配置 Gitee（码云）代码仓库

## 第一步：安装 Gitee 插件

1. 进入：**系统管理** → **插件管理**
2. 切换到 **"可选插件"** 标签
3. 搜索并安装：
   - **Gitee Plugin**（Gitee 官方插件）
   - **Git Plugin**（通常已安装，用于 Git 操作）
   - **Pipeline**（如果未安装，用于 Pipeline 构建）
4. 安装后重启 Jenkins（如提示）

## 第二步：配置 Gitee 连接

### 2.1 进入 Gitee 配置页面

1. 进入：**系统管理** → **系统配置**
2. 找到 **"Gitee 配置"** 部分

### 2.2 配置 Gitee 连接信息

- **连接名称**：`gitee`（自定义名称）
- **Gitee 域名 URL**：`https://gitee.com`（默认，如果是私有部署则修改）
- **凭据**：点击 **"添加"** 按钮添加凭据

### 2.3 添加 Gitee 凭据

有两种方式添加凭据：

#### 方式 1：使用用户名和密码（推荐用于 HTTPS）

1. 点击 **"添加"** → 选择 **"Jenkins"**
2. 填写凭据信息：
   - **类型**：选择 `Username with password`
   - **范围**：选择 `全局`
   - **用户名**：你的 Gitee 用户名或邮箱
   - **密码**：你的 Gitee 密码（或访问令牌）
   - **ID**：`gitee-credentials`（自定义，用于后续引用）
   - **描述**：`Gitee 代码仓库凭据`
3. 点击 **"确定"** 保存

#### 方式 2：使用 SSH 密钥（推荐用于 SSH）

1. 在服务器上生成 SSH 密钥（如果还没有）：
```bash
ssh-keygen -t rsa -b 4096 -C "your_email@example.com" -f ~/.ssh/gitee_rsa
```

2. 查看公钥内容：
```bash
cat ~/.ssh/gitee_rsa.pub
```

3. 将公钥添加到 Gitee：
   - 登录 Gitee → 设置 → SSH 公钥
   - 粘贴公钥内容并保存

4. 在 Jenkins 中添加 SSH 凭据：
   - **类型**：选择 `SSH Username with private key`
   - **范围**：选择 `全局`
   - **用户名**：`git`（Gitee SSH 用户名）
   - **私钥**：选择 `Enter directly`，粘贴私钥内容
   - **ID**：`gitee-ssh-credentials`
   - **描述**：`Gitee SSH 密钥`

### 2.4 测试连接

1. 在 Gitee 配置页面，点击 **"Test Connection"**
2. 如果显示 **"Success"**，说明配置成功

## 第三步：创建 Pipeline Job

### 3.1 创建新任务

1. 点击 **"新建任务"**
2. 输入任务名称，例如：`finance-api`
3. 选择 **"流水线"（Pipeline）**
4. 点击 **"确定"**

### 3.2 配置 Pipeline

#### 方式 1：Pipeline script from SCM（推荐）

1. 在 Pipeline 配置中，选择 **"Pipeline script from SCM"**
2. **SCM**：选择 `Git`
3. **Repository URL**：填写你的 Gitee 仓库地址
   - HTTPS：`https://gitee.com/your-username/finance.git`
   - SSH：`git@gitee.com:your-username/finance.git`
4. **凭据**：选择之前创建的凭据
5. **分支**：`*/main` 或 `*/master`（根据你的主分支名称）
6. **脚本路径**：`Jenkinsfile`（如果使用 Jenkinsfile，否则留空）

#### 方式 2：直接编写 Pipeline 脚本

在 **"Pipeline"** 部分选择 **"Pipeline script"**，然后粘贴以下脚本：

```groovy
pipeline {
    agent any
    
    environment {
        // Gitee 仓库信息
        GITEE_REPO = 'https://gitee.com/your-username/finance.git'
        GITEE_BRANCH = 'main'
        
        // 项目路径
        PROJECT_PATH = '/root/finance/api/backend'
        API_PATH = '/root/finance/api'
    }
    
    stages {
        stage('拉取代码') {
            steps {
                script {
                    echo "=========================================="
                    echo "从 Gitee 拉取代码"
                    echo "仓库: ${GITEE_REPO}"
                    echo "分支: ${GITEE_BRANCH}"
                    echo "=========================================="
                    
                    // 检查目录是否存在
                    sh """
                        if [ ! -d "${API_PATH}" ]; then
                            echo "创建项目目录..."
                            mkdir -p ${API_PATH}
                        fi
                    """
                    
                    // 拉取代码
                    dir("${API_PATH}") {
                        checkout([
                            $class: 'GitSCM',
                            branches: [[name: "*/${GITEE_BRANCH}"]],
                            userRemoteConfigs: [[
                                url: "${GITEE_REPO}",
                                credentialsId: 'gitee-credentials'  // 使用之前创建的凭据 ID
                            ]]
                        ])
                        
                        // 显示最新提交信息
                        sh """
                            echo "当前分支:"
                            git branch
                            echo "最新提交:"
                            git log -1 --pretty=format:"%h - %an, %ar : %s"
                        """
                    }
                }
            }
        }
        
        stage('检查环境') {
            steps {
                script {
                    sh """
                        echo "检查 Python 环境..."
                        python3.10 --version || python3 --version
                        which uv || echo "uv 未在 PATH 中"
                    """
                }
            }
        }
        
        stage('安装依赖') {
            steps {
                script {
                    dir("${PROJECT_PATH}") {
                        sh """
                            echo "安装 Python 依赖..."
                            export PATH="\$HOME/.cargo/bin:\$PATH"
                            uv sync
                        """
                    }
                }
            }
        }
        
        stage('运行测试') {
            steps {
                script {
                    dir("${PROJECT_PATH}") {
                        sh """
                            echo "运行测试..."
                            export PATH="\$HOME/.cargo/bin:\$PATH"
                            uv run pytest || echo "测试失败，但继续部署"
                        """
                    }
                }
            }
        }
        
        stage('部署服务') {
            steps {
                script {
                    sh """
                        echo "重启服务..."
                        sudo systemctl restart finance-api || echo "服务重启失败"
                        sleep 5
                        sudo systemctl status finance-api || true
                    """
                }
            }
        }
    }
    
    post {
        success {
            echo "部署成功！"
        }
        failure {
            echo "部署失败！"
        }
    }
}
```

## 第四步：配置 Webhook 自动触发（可选）

### 4.1 在 Gitee 仓库中配置 Webhook

1. 进入你的 Gitee 仓库
2. 点击 **"管理"** → **"WebHooks"** → **"添加 WebHook"**
3. 填写 Webhook 信息：
   - **URL**：`http://your-jenkins-server:8080/gitee-project/trigger`
     - 或者：`http://your-jenkins-server:8080/project/finance-api/build?token=YOUR_TOKEN`
   - **触发事件**：选择 `Push`（推送代码时触发）
   - **密码**：（可选）设置一个密码用于验证
4. 点击 **"添加"**

### 4.2 在 Jenkins 中配置触发

1. 进入任务配置页面
2. 在 **"构建触发器"** 部分：
   - 勾选 **"Gitee webhook 触发构建"**
   - 或者勾选 **"Build when a change is pushed to Gitee"**
3. 保存配置

### 4.3 生成构建令牌（如果使用 URL 触发）

1. 在任务配置页面，找到 **"构建触发器"**
2. 勾选 **"触发远程构建"**
3. **身份验证令牌**：输入一个令牌，例如：`finance-api-token-2025`
4. 保存后，Webhook URL 为：
   ```
   http://your-jenkins-server:8080/job/finance-api/build?token=finance-api-token-2025
   ```

## 第五步：配置多分支 Pipeline（可选）

如果需要支持多个分支自动构建：

1. 创建新任务，选择 **"多分支流水线"**
2. 配置：
   - **项目名称**：`finance-api-multibranch`
   - **分支源**：选择 `Gitee`
   - **凭据**：选择之前创建的凭据
   - **仓库 URL**：`https://gitee.com/your-username/finance.git`
   - **扫描分支**：可以指定分支模式，如 `*/main`, `*/develop`
3. 保存后，Jenkins 会自动扫描仓库并创建对应分支的构建任务

## 第六步：测试配置

### 6.1 手动触发构建

1. 进入任务页面
2. 点击 **"立即构建"**
3. 查看构建日志，确认：
   - 代码拉取成功
   - 依赖安装成功
   - 构建/部署成功

### 6.2 测试 Webhook 触发

1. 在 Gitee 仓库中提交代码
2. 查看 Jenkins 是否自动触发构建
3. 检查构建日志

## 常见问题

### 1. 凭据验证失败

**问题**：拉取代码时提示认证失败

**解决方案**：
- 检查凭据的用户名和密码是否正确
- 如果使用 HTTPS，确保密码是 Gitee 密码或访问令牌
- 如果使用 SSH，确保公钥已添加到 Gitee

### 2. 无法访问 Gitee 仓库

**问题**：提示无法连接到 Gitee

**解决方案**：
- 检查服务器网络连接
- 检查防火墙设置
- 如果是私有仓库，确保凭据有访问权限

### 3. Webhook 不触发

**问题**：推送代码后 Jenkins 没有自动构建

**解决方案**：
- 检查 Webhook URL 是否正确
- 检查 Jenkins 是否可以从外网访问
- 检查 Gitee Webhook 日志，查看是否有错误信息
- 尝试手动访问 Webhook URL 测试

### 4. 权限问题

**问题**：构建时提示权限不足

**解决方案**：
```bash
# 确保 Jenkins 用户有项目目录的权限
sudo chown -R jenkins:jenkins /root/finance
# 或者将 Jenkins 用户添加到 sudoers（谨慎使用）
sudo usermod -aG sudo jenkins
```

## 推荐配置

### 使用 Jenkinsfile（推荐）

在项目根目录创建 `Jenkinsfile`，将 Pipeline 脚本版本化：

```groovy
// Jenkinsfile
pipeline {
    agent any
    
    environment {
        ENV_PROFILE = 'staging'  // 或从参数传入
    }
    
    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }
        
        stage('Build') {
            steps {
                sh '''
                    cd api/backend
                    export PATH="$HOME/.cargo/bin:$PATH"
                    export ENV_PROFILE=staging
                    uv sync
                '''
            }
        }
        
        stage('Deploy') {
            steps {
                sh '''
                    sudo systemctl restart finance-api
                '''
            }
        }
    }
}
```

然后在 Jenkins 中配置：
- **Pipeline script from SCM**
- **脚本路径**：`Jenkinsfile`

这样 Pipeline 脚本会随代码一起版本管理，更易维护。

## 安全建议

1. **使用访问令牌而非密码**：
   - Gitee → 设置 → 安全设置 → 私人令牌
   - 创建令牌并用于 Jenkins 凭据

2. **限制 Webhook 访问**：
   - 使用防火墙限制 Webhook URL 的访问来源
   - 在 Webhook 中设置密码验证

3. **定期更新凭据**：
   - 定期更换访问令牌
   - 使用最小权限原则











