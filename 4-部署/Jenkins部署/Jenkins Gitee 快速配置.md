# Jenkins Gitee 快速配置步骤

## 一、安装插件（5分钟）

1. **系统管理** → **插件管理** → **可选插件**
2. 搜索并安装：**Gitee Plugin**
3. 安装后重启 Jenkins

## 二、配置 Gitee 连接（5分钟）

### 2.1 添加 Gitee 凭据

1. **系统管理** → **凭据管理** → **系统** → **全局凭据** → **添加凭据**
2. 选择类型：**Username with password**
3. 填写信息：
   - **用户名**：你的 Gitee 用户名
   - **密码**：你的 Gitee 密码（或访问令牌）
   - **ID**：`gitee-credentials`
   - **描述**：`Gitee 代码仓库凭据`
4. 点击 **"确定"**

### 2.2 配置 Gitee 连接

1. **系统管理** → **系统配置** → 找到 **"Gitee 配置"**
2. 点击 **"添加"**
3. 填写：
   - **连接名称**：`gitee`
   - **Gitee 域名 URL**：`https://gitee.com`
   - **凭据**：选择刚才创建的 `gitee-credentials`
4. 点击 **"Test Connection"** 测试连接
5. 点击 **"保存"**

## 三、创建 Pipeline 任务（10分钟）

### 3.1 创建任务

1. 点击 **"新建任务"**
2. 任务名称：`finance-api`
3. 选择：**流水线（Pipeline）**
4. 点击 **"确定"**

### 3.2 配置 Pipeline（使用 Gitee）

在 Pipeline 配置中：

**方式 A：从 Gitee 拉取代码（推荐）**

```groovy
pipeline {
    agent any
    
    environment {
        PROJECT_PATH = '/root/finance/api/backend'
        ENV_PROFILE = 'staging'
    }
    
    stages {
        stage('拉取代码') {
            steps {
                dir('/root/finance/api') {
                    checkout([
                        $class: 'GitSCM',
                        branches: [[name: '*/main']],  // 修改为你的主分支
                        userRemoteConfigs: [[
                            url: 'https://gitee.com/your-username/finance.git',  // 修改为你的仓库地址
                            credentialsId: 'gitee-credentials'
                        ]]
                    ])
                }
            }
        }
        
        stage('安装依赖') {
            steps {
                dir("${PROJECT_PATH}") {
                    sh '''
                        export PATH="$HOME/.cargo/bin:$PATH"
                        export ENV_PROFILE=staging
                        uv sync
                    '''
                }
            }
        }
        
        stage('部署服务') {
            steps {
                sh '''
                    sudo systemctl restart finance-api
                    sleep 3
                    sudo systemctl status finance-api
                '''
            }
        }
    }
}
```

**方式 B：使用 Jenkinsfile（更推荐）**

1. 在项目根目录创建 `Jenkinsfile`
2. 在 Jenkins 中配置：
   - **Pipeline script from SCM**
   - **SCM**：`Git`
   - **Repository URL**：`https://gitee.com/your-username/finance.git`
   - **凭据**：`gitee-credentials`
   - **分支**：`*/main`
   - **脚本路径**：`Jenkinsfile`

## 四、配置 Webhook 自动触发（可选，5分钟）

### 4.1 在 Jenkins 中生成令牌

1. 进入任务配置
2. **构建触发器** → 勾选 **"触发远程构建"**
3. **身份验证令牌**：输入 `finance-api-token`
4. 保存

### 4.2 在 Gitee 中配置 Webhook

1. 进入 Gitee 仓库 → **管理** → **WebHooks** → **添加 WebHook**
2. **URL**：`http://your-jenkins-ip:8080/job/finance-api/build?token=finance-api-token`
3. **触发事件**：勾选 **"Push"**
4. 点击 **"添加"**

## 五、测试

1. 点击 **"立即构建"** 测试手动构建
2. 在 Gitee 中推送代码，测试自动触发

## 快速检查清单

- [ ] Gitee Plugin 已安装
- [ ] Gitee 凭据已创建（ID: `gitee-credentials`）
- [ ] Gitee 连接测试成功
- [ ] Pipeline 任务已创建
- [ ] 代码拉取成功
- [ ] Webhook 已配置（可选）

## 常用 Gitee 仓库地址格式

- HTTPS：`https://gitee.com/username/repo.git`
- SSH：`git@gitee.com:username/repo.git`

## 获取 Gitee 访问令牌（推荐）

如果不想使用密码，可以使用访问令牌：

1. Gitee → **设置** → **安全设置** → **私人令牌**
2. 点击 **"生成新令牌"**
3. 勾选权限：`projects`（代码访问权限）
4. 生成后复制令牌，用于 Jenkins 凭据的密码字段











