# Docker容器化部署

<cite>
**本文引用的文件**   
- [backend/pom.xml](file://backend/pom.xml)
- [backend/api/pom.xml](file://backend/api/pom.xml)
- [backend/api/src/main/resources/application.yml](file://backend/api/src/main/resources/application.yml)
- [backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java)
- [backend/business/pom.xml](file://backend/business/pom.xml)
- [backend/domain/pom.xml](file://backend/domain/pom.xml)
- [web/package.json](file://web/package.json)
- [web/vite.config.ts](file://web/vite.config.ts)
- [web/index.html](file://web/index.html)
- [.github/workflows/ci.yml](file://.github/workflows/ci.yml)
</cite>

## 目录
1. [简介](#简介)
2. [项目结构](#项目结构)
3. [核心组件](#核心组件)
4. [架构总览](#架构总览)
5. [详细组件分析](#详细组件分析)
6. [依赖关系分析](#依赖关系分析)
7. [性能考虑](#性能考虑)
8. [故障排查指南](#故障排查指南)
9. [结论](#结论)
10. [附录](#附录)

## 简介
本文件面向Spring Boot后端与React前端的Docker容器化与编排部署，覆盖以下主题：
- 后端镜像构建：基础镜像选择、Maven多模块打包、应用入口与端口配置
- 前端镜像构建：静态资源构建与Nginx服务
- 多阶段构建优化镜像体积
- 环境变量管理与配置外部化
- Docker Compose编排数据库、应用与反向代理
- 生产环境最佳实践与安全加固建议

## 项目结构
仓库采用前后端分离的多模块工程：
- backend：Spring Boot聚合工程，包含api、business、domain等子模块，使用Maven管理依赖与构建
- web：基于Vite + React的前端工程，通过TypeScript与Ant Design开发
- .github/workflows/ci.yml：CI流水线，包含后端质量检查与前端构建

```mermaid
graph TB
subgraph "后端"
A["聚合POM<br/>backend/pom.xml"]
B["API模块<br/>backend/api/pom.xml"]
C["业务模块<br/>backend/business/pom.xml"]
D["领域模块<br/>backend/domain/pom.xml"]
E["应用启动类<br/>ScaffoldApplication.java"]
F["应用配置<br/>application.yml"]
end
subgraph "前端"
G["包脚本与依赖<br/>package.json"]
H["Vite配置<br/>vite.config.ts"]
I["入口HTML<br/>index.html"]
end
A --> B
A --> C
A --> D
B --> E
B --> F
G --> H
G --> I
```

**图表来源** 
- [backend/pom.xml:1-130](file://backend/pom.xml#L1-L130)
- [backend/api/pom.xml:1-29](file://backend/api/pom.xml#L1-L29)
- [backend/business/pom.xml:1-19](file://backend/business/pom.xml#L1-L19)
- [backend/domain/pom.xml:1-18](file://backend/domain/pom.xml#L1-L18)
- [backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java:1-19](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java#L1-L19)
- [backend/api/src/main/resources/application.yml:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)
- [web/package.json:1-26](file://web/package.json#L1-L26)
- [web/vite.config.ts:1-18](file://web/vite.config.ts#L1-L18)
- [web/index.html:1-15](file://web/index.html#L1-L15)

**章节来源**
- [backend/pom.xml:1-130](file://backend/pom.xml#L1-L130)
- [backend/api/pom.xml:1-29](file://backend/api/pom.xml#L1-L29)
- [web/package.json:1-26](file://web/package.json#L1-L26)
- [web/vite.config.ts:1-18](file://web/vite.config.ts#L1-L18)

## 核心组件
- 后端入口与打包
  - Spring Boot主类位于api模块，负责启动应用并扫描相关包
  - api模块使用spring-boot-maven-plugin生成可执行Jar，指定mainClass
- 配置与环境变量
  - application.yml中server.port、数据源URL/用户名/密码均支持环境变量注入
- 前端构建
  - package.json定义build脚本（tsc + vite build）
  - vite.config.ts提供开发服务器与API代理配置

**章节来源**
- [backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java:1-19](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java#L1-L19)
- [backend/api/pom.xml:18-28](file://backend/api/pom.xml#L18-L28)
- [backend/api/src/main/resources/application.yml:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)
- [web/package.json:6-10](file://web/package.json#L6-L10)
- [web/vite.config.ts:7-18](file://web/vite.config.ts#L7-L18)

## 架构总览
下图展示容器化后的整体架构：Nginx作为反向代理对外暴露HTTP服务，将/api请求转发至Spring Boot后端；后端连接MySQL数据库。所有服务通过Docker Compose编排。

```mermaid
graph TB
Client["浏览器客户端"] --> Nginx["Nginx 反向代理<br/>端口 80"]
Nginx --> Web["React 静态资源<br/>dist 目录"]
Nginx --> API["Spring Boot 应用<br/>端口 8080"]
API --> DB["MySQL 数据库<br/>端口 3306"]
```

[此图为概念性架构图，不直接映射具体源码文件]

## 详细组件分析

### 后端镜像构建（Spring Boot）
- 基础镜像选择
  - 推荐JRE精简镜像（如eclipse-temurin:17-jre-alpine），仅包含运行期依赖，减小镜像体积
- 多阶段构建
  - 第一阶段：安装JDK与Maven，拉取依赖并执行mvn clean package，产出可执行Jar
  - 第二阶段：仅复制运行时所需文件（JRE与Jar），避免携带构建工具与源码
- 应用打包与入口
  - 使用spring-boot-maven-plugin打包，mainClass为com.scaffold.api.ScaffoldApplication
- 端口配置
  - application.yml的server.port默认8080，可通过环境变量覆盖
- 数据源配置
  - DB_URL、DB_USERNAME、DB_PASSWORD通过环境变量注入，便于不同环境切换

```mermaid
flowchart TD
Start(["开始构建"]) --> Stage1["阶段一：构建环境<br/>安装JDK/Maven，下载依赖，执行 mvn clean package"]
Stage1 --> Jar["生成可执行Jar"]
Jar --> Stage2["阶段二：运行环境<br/>仅复制JRE与Jar"]
Stage2 --> Run["运行容器<br/>java -jar app.jar"]
Run --> End(["结束"])
```

**图表来源** 
- [backend/api/pom.xml:18-28](file://backend/api/pom.xml#L18-L28)
- [backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java:14-18](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java#L14-L18)
- [backend/api/src/main/resources/application.yml:3-11](file://backend/api/src/main/resources/application.yml#L3-L11)

**章节来源**
- [backend/api/pom.xml:18-28](file://backend/api/pom.xml#L18-L28)
- [backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java:14-18](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java#L14-L18)
- [backend/api/src/main/resources/application.yml:3-11](file://backend/api/src/main/resources/application.yml#L3-L11)

### 前端镜像构建（React + Vite + Nginx）
- 构建产物
  - npm run build输出静态资源到dist目录
- 服务方式
  - 使用Nginx镜像提供静态文件服务，将根路径指向dist
- 反向代理
  - Nginx将/api请求转发至后端服务（例如http://api:8080）
- 开发代理
  - vite.config.ts在开发时代理/api到本地8080，便于联调

```mermaid
sequenceDiagram
participant U as "用户浏览器"
participant N as "Nginx"
participant W as "静态资源(dist)"
participant S as "Spring Boot 后端"
U->>N : GET / (首页)
N-->>U : 返回 index.html 与静态资源
U->>N : GET /api/...
N->>S : 转发请求到 http : //api : 8080/api/...
S-->>N : 返回JSON响应
N-->>U : 返回JSON响应
```

**图表来源** 
- [web/package.json:6-10](file://web/package.json#L6-L10)
- [web/vite.config.ts:9-17](file://web/vite.config.ts#L9-L17)

**章节来源**
- [web/package.json:6-10](file://web/package.json#L6-L10)
- [web/vite.config.ts:9-17](file://web/vite.config.ts#L9-L17)

### 环境变量管理与配置外部化
- 后端环境变量
  - SERVER_PORT：覆盖服务端口
  - DB_URL、DB_USERNAME、DB_PASSWORD：数据库连接信息
- 前端环境变量
  - 可在构建时通过Vite的环境变量机制注入API地址（例如VITE_API_BASE_URL），并在代码中引用
- 安全建议
  - 敏感信息不要写入镜像或版本库，使用环境变量或密钥管理服务注入

**章节来源**
- [backend/api/src/main/resources/application.yml:3-11](file://backend/api/src/main/resources/application.yml#L3-L11)

### Docker Compose编排
- 服务划分
  - db：MySQL数据库
  - api：Spring Boot应用
  - web：Nginx静态资源服务
- 网络与端口
  - web对外暴露80端口，api内部端口8080，db内部端口3306
- 依赖与健康检查
  - 使用depends_on与healthcheck确保服务启动顺序与可用性
- 配置挂载
  - 可将application.yml与Nginx配置文件以只读卷挂载，实现配置外部化

```mermaid
graph TB
subgraph "Compose 网络"
W["web:80"] --> A["api:8080"]
A --> D["db:3306"]
end
```

[此图为概念性编排图，不直接映射具体源码文件]

### CI/CD集成要点
- 后端质量门
  - 使用Maven执行verify，触发Checkstyle、JaCoCo覆盖率与集成测试
  - 集成测试依赖MySQL服务（由GitHub Actions service提供）
- 前端检查与构建
  - 使用Node 20执行npm install、tsc类型检查与构建

**章节来源**
- [.github/workflows/ci.yml:18-53](file://.github/workflows/ci.yml#L18-L53)
- [.github/workflows/ci.yml:62-81](file://.github/workflows/ci.yml#L62-L81)

## 依赖关系分析
后端多模块依赖关系如下：
- api依赖framework与business
- business依赖framework与domain
- domain依赖framework与MyBatis、MySQL驱动

```mermaid
graph LR
Framework["scaffold-framework"] --> API["scaffold-api"]
Framework --> Business["scaffold-business"]
Framework --> Domain["scaffold-domain"]
Domain --> Business
Business --> API
```

**图表来源** 
- [backend/api/pom.xml:13-17](file://backend/api/pom.xml#L13-L17)
- [backend/business/pom.xml:13-17](file://backend/business/pom.xml#L13-L17)
- [backend/domain/pom.xml:13-17](file://backend/domain/pom.xml#L13-L17)

**章节来源**
- [backend/api/pom.xml:13-17](file://backend/api/pom.xml#L13-L17)
- [backend/business/pom.xml:13-17](file://backend/business/pom.xml#L13-L17)
- [backend/domain/pom.xml:13-17](file://backend/domain/pom.xml#L13-L17)

## 性能考虑
- 镜像体积优化
  - 使用JRE精简镜像与多阶段构建，剔除构建工具与源码
  - 合并RUN指令、清理缓存，减少层数与体积
- 运行时优化
  - 合理设置JVM参数（堆大小、GC策略），结合容器内存限制
  - 启用GZIP压缩与静态资源缓存（Nginx）
- 构建缓存
  - 利用Docker BuildKit缓存依赖层，加速重复构建

[本节为通用指导，不直接分析具体文件]

## 故障排查指南
- 后端无法启动
  - 检查SERVER_PORT是否被占用
  - 校验DB_URL、DB_USERNAME、DB_PASSWORD是否正确
  - 查看容器日志定位异常堆栈
- 前端无法访问API
  - 确认Nginx反向代理规则是否将/api转发到正确的后端服务名与端口
  - 检查跨域与CORS配置（如需）
- 数据库连接失败
  - 验证MySQL服务健康状态与网络连通性
  - 检查初始化脚本与权限配置

**章节来源**
- [backend/api/src/main/resources/application.yml:3-11](file://backend/api/src/main/resources/application.yml#L3-L11)
- [web/vite.config.ts:9-17](file://web/vite.config.ts#L9-L17)

## 结论
通过多阶段构建与Nginx静态服务，结合Docker Compose编排数据库与应用，可实现前后端一体化部署。配合环境变量与配置外部化，能够灵活适配不同环境。遵循生产最佳实践与安全加固建议，可提升系统的稳定性与安全性。

[本节为总结性内容，不直接分析具体文件]

## 附录
- 关键命令参考
  - 后端构建：在backend目录下执行Maven构建，生成可执行Jar
  - 前端构建：在web目录下执行npm run build，生成dist静态资源
  - 容器运行：使用docker compose up启动全部服务
- 环境变量清单
  - SERVER_PORT：后端服务端口
  - DB_URL、DB_USERNAME、DB_PASSWORD：数据库连接信息
  - 前端API地址：通过构建环境变量注入（如VITE_API_BASE_URL）

[本节为补充说明，不直接分析具体文件]