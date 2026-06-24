# Campus Repair System 校园报修管理系统

一个基于 Spring Boot + HarmonyOS 的校园报修管理系统，支持学生报修、维修工接单处理、管理员管理等功能。

## 项目结构

- `campus-repair-server` - Spring Boot 后端服务
- `campus-repair-harmony` - HarmonyOS 前端应用
- `campus-repair-frontend-demo` - Web 前端演示（可选）

## 功能特性

### 学生端
- 提交报修申请（支持图片上传）
- 查看报修进度
- 对已完成工单进行评价
- AI智能助手解答报修问题

### 维修工端
- 查看待处理任务列表
- 接单处理
- 开始维修、完成维修
- 查看工单详情和报修图片

### 管理员端
- 用户管理
- 报修类型管理
- 工单分配
- 数据统计分析

## 技术栈

### 后端
- Spring Boot 2.7.x
- Spring Security + JWT
- MyBatis Plus
- MySQL
- 通义千问AI API

### 前端
- HarmonyOS ArkTS
- ArkUI组件库

## 快速开始

### 后端部署

1. 安装依赖
   - JDK 1.8+
   - MySQL 8.0+
   - Maven 3.6+

2. 创建数据库
   ```sql
   CREATE DATABASE campus_repair;
   ```

3. 配置文件
   ```bash
   cd campus-repair-server/src/main/resources
   cp application.yml.example application.yml
   # 编辑 application.yml 配置数据库连接和JWT密钥
   ```

4. 启动服务
   ```bash
   cd campus-repair-server
   mvn spring-boot:run
   ```

5. 访问API文档
   http://localhost:8080/swagger-ui/

### 前端部署

1. 安装 DevEco Studio

2. 打开项目
   ```
   campus-repair-harmony
   ```

3. 配置后端地址（如需修改）
   编辑 `entry/src/main/ets/http/ApiConfig.ets`

4. 运行项目
   在 DevEco Studio 中点击运行按钮

## 默认账号

| 角色 | 用户名 | 密码 |
|------|--------|------|
| 管理员 | admin | 123456 |
| 维修工 | worker001 | 123456 |
| 维修工 | worker002 | 123456 |
| 学生 | student001 | 123456 |

## API 接口

### 认证
- POST `/api/auth/login` - 登录
- POST `/api/auth/register` - 注册
- GET `/api/auth/info` - 获取用户信息

### 报修工单
- POST `/api/order/create` - 创建工单
- GET `/api/order/my-list` - 我的工单列表
- GET `/api/order/detail/{id}` - 工单详情
- PUT `/api/order/cancel/{id}` - 取消工单
- POST `/api/order/evaluate/{id}` - 评价工单

### 维修任务
- GET `/api/task/my` - 我的任务列表
- POST `/api/task/accept/{id}` - 接单
- POST `/api/task/start/{id}` - 开始维修
- POST `/api/task/complete/{id}` - 完成维修

### 管理后台
- GET `/api/admin/users` - 用户列表
- GET `/api/admin/categories` - 报修类型
- GET `/api/admin/orders` - 工单管理
- POST `/api/admin/order/assign/{id}` - 分配工单

## License

MIT License