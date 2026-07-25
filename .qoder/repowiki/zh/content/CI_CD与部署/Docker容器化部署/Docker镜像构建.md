# Docker镜像构建

<cite>
**本文引用的文件**   
- [backend/pom.xml](file://backend/pom.xml)
- [backend/api/src/main/resources/application.yml](file://backend/api/src/main/resources/application.yml)
- [backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java)
- [web/package.json](file://web/package.json)
- [web/vite.config.ts](file://web/vite.config.ts)
- [.github/workflows/ci.yml](file://.github/workflows/ci.yml)
- [README.md](file://README.md)
</cite>

## 目录
1. [简介](#简介)
2. [项目结构](#项目结构)
3. [核心组件](#核心组件)
4. [架构总览](#架构总览)
5. [详细组件分析](#详细组件分析)
6. [依赖关系分析](#依赖关系分析)
7. [性能与体积优化](#性能与体积优化)
8. [故障排查指南](#故障排查指南)
9. [结论](#结论)
10. [附录：完整Dockerfile示例与说明](#附录完整dockerfile示例与说明)

## 简介
本文件面向生产环境，提供针对本仓库的Spring Boot后端与React前端的Docker镜像构建方案。内容涵盖：
- 基础镜像选择（推荐 eclipse-temurin:17-jre）
- 多阶段构建优化（前端静态资源构建、后端JAR打包）
- 依赖缓存策略（Maven/Node依赖层分离）
- JAR包打包与最小化生产镜像
- Nginx容器化配置（仅服务静态资源）
- JVM参数调优与内存限制
- 可复用的Dockerfile模板与指令详解

## 项目结构
本项目为前后端分离：
- 后端：Spring Boot 3.2 + Java 17，Maven多模块聚合工程，入口类位于 backend/api 模块
- 前端：React + Vite + TypeScript，构建产物为静态文件，默认开发端口3000，API代理到后端8080

```mermaid
graph TB
subgraph "后端"
A["backend/pom.xml<br/>聚合根与插件"] --> B["api 模块<br/>ScaffoldApplication.java"]
A --> C["application.yml<br/>数据源与端口"]
end
subgraph "前端"
D["web/package.json<br/>脚本与依赖"] --> E["vite.config.ts<br/>开发与代理配置"]
end
F[".github/workflows/ci.yml<br/>CI质量门"] --> A
F --> D
```

图表来源
- [backend/pom.xml:1-130](file://backend/pom.xml#L1-L130)
- [backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java:1-19](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java#L1-L19)
- [backend/api/src/main/resources/application.yml:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)
- [web/package.json:1-26](file://web/package.json#L1-L26)
- [web/vite.config.ts:1-18](file://web/vite.config.ts#L1-L18)
- [.github/workflows/ci.yml:1-81](file://.github/workflows/ci.yml#L1-L81)

章节来源
- [backend/pom.xml:1-130](file://backend/pom.xml#L1-L130)
- [web/package.json:1-26](file://web/package.json#L1-L26)
- [web/vite.config.ts:1-18](file://web/vite.config.ts#L1-L18)
- [.github/workflows/ci.yml:1-81](file://.github/workflows/ci.yml#L1-L81)

## 核心组件
- 后端启动入口：ScaffoldApplication（Spring Boot 应用主类）
- 后端配置：application.yml（端口、数据库连接等）
- 前端构建脚本：package.json（build/dev/preview）
- 前端代理：vite.config.ts（开发时代理 /api 到后端）
- CI流水线：.github/workflows/ci.yml（JDK 17、Node 20、Maven验证、TypeScript检查与构建）

章节来源
- [backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java:1-19](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java#L1-L19)
- [backend/api/src/main/resources/application.yml:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)
- [web/package.json:1-26](file://web/package.json#L1-L26)
- [web/vite.config.ts:1-18](file://web/vite.config.ts#L1-L18)
- [.github/workflows/ci.yml:1-81](file://.github/workflows/ci.yml#L1-L81)

## 架构总览
下图展示从源码到生产镜像的整体流程：前端静态资源构建、后端Maven构建、最终运行镜像。

```mermaid
sequenceDiagram
participant Dev as "开发者"
participant CI as "CI/本地构建"
participant Node as "Node 构建阶段"
participant Maven as "Maven 构建阶段"
participant Image as "运行镜像"
Dev->>CI : 触发构建
CI->>Node : npm install && npm run build
Node-->>CI : web/dist 静态资源
CI->>Maven : mvn -B clean package -DskipTests
Maven-->>CI : api/target/*.jar
CI->>Image : 多阶段构建合并产物
Image-->>Dev : 可运行的后端镜像(含Nginx可选)
```

图表来源
- [web/package.json:1-26](file://web/package.json#L1-L26)
- [backend/pom.xml:1-130](file://backend/pom.xml#L1-L130)
- [.github/workflows/ci.yml:1-81](file://.github/workflows/ci.yml#L1-L81)

## 详细组件分析

### 后端镜像构建要点
- 基础镜像：eclipse-temurin:17-jre（轻量JRE，满足Java 17运行需求）
- 构建阶段：使用多阶段构建，第一阶段安装Maven并编译打包，第二阶段仅复制JAR与运行时依赖
- 依赖缓存：将Maven仓库与pom.xml分层，提升缓存命中率
- 运行参数：通过环境变量注入SERVER_PORT、DB_URL、DB_USERNAME、DB_PASSWORD
- JVM优化：启用ZGC或G1GC、设置堆大小、元空间、GC日志、容器感知参数

章节来源
- [backend/pom.xml:1-130](file://backend/pom.xml#L1-L130)
- [backend/api/src/main/resources/application.yml:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)
- [backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java:1-19](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java#L1-L19)

### 前端静态资源构建与Nginx容器化
- 构建命令：npm install && npm run build（生成web/dist）
- 代理配置：开发时vite.config.ts将/api代理到后端8080；生产环境由Nginx反向代理
- Nginx镜像：基于nginx:alpine，挂载web/dist并提供静态服务
- 反向代理：/api转发至后端服务（如springboot:8080），其他路径返回静态资源

章节来源
- [web/package.json:1-26](file://web/package.json#L1-L26)
- [web/vite.config.ts:1-18](file://web/vite.config.ts#L1-L18)

### CI与构建一致性
- CI中后端使用Temurin JDK 17与Maven缓存，执行mvn verify
- 前端使用Node 20，执行tsc类型检查与构建
- 建议镜像构建与CI保持一致的基础镜像与工具版本

章节来源
- [.github/workflows/ci.yml:1-81](file://.github/workflows/ci.yml#L1-L81)

## 依赖关系分析
- 后端依赖：Spring Boot 3.2、MyBatis、MySQL驱动，由父POM统一管理
- 前端依赖：React、Ant Design、Vite、TypeScript，由package.json管理
- 构建产物：后端JAR、前端静态资源（web/dist）

```mermaid
graph LR
P["backend/pom.xml"] --> API["api 模块"]
P --> BUS["business 模块"]
P --> DOM["domain 模块"]
P --> FWK["framework 模块"]
WPKG["web/package.json"] --> VITE["vite.config.ts"]
WPKG --> REACT["React生态"]
```

图表来源
- [backend/pom.xml:1-130](file://backend/pom.xml#L1-L130)
- [web/package.json:1-26](file://web/package.json#L1-L26)
- [web/vite.config.ts:1-18](file://web/vite.config.ts#L1-L18)

章节来源
- [backend/pom.xml:1-130](file://backend/pom.xml#L1-L130)
- [web/package.json:1-26](file://web/package.json#L1-L26)

## 性能与体积优化
- 基础镜像选择：优先使用jre而非jdk，减小镜像体积
- 多阶段构建：分离构建环境与运行环境，避免携带编译器与中间文件
- 依赖缓存：按层缓存Maven仓库与Node_modules，加速增量构建
- 压缩与精简：开启Jar优化（如Spring Boot的布局优化）、移除测试代码与文档
- JVM调优：根据容器内存限制合理设置-Xms/-Xmx，启用容器感知参数，减少GC停顿
- 网络与安全：仅暴露必要端口，使用非root用户运行，定期更新基础镜像

[本节为通用指导，不直接分析具体文件]

## 故障排查指南
- 端口冲突：确认SERVER_PORT未被占用，且容器映射正确
- 数据库连接：校验DB_URL、用户名、密码与环境变量注入
- 构建失败：检查Maven/Node版本是否与CI一致，清理缓存后重试
- 静态资源404：确认Nginx挂载路径与dist目录存在，反向代理规则正确
- 内存溢出：调整JVM堆大小与容器内存限制，观察GC日志定位问题

章节来源
- [backend/api/src/main/resources/application.yml:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)
- [.github/workflows/ci.yml:1-81](file://.github/workflows/ci.yml#L1-L81)

## 结论
通过多阶段构建、分层缓存与合理的JVM调优，可为本项目的Spring Boot后端与React前端构建出体积小、启动快、稳定性高的生产镜像。建议在CI中统一基础镜像与工具链，确保构建一致性与可重复性。

[本节为总结，不直接分析具体文件]

## 附录：完整Dockerfile示例与说明

以下提供可直接用于本项目的Dockerfile模板与说明。请根据实际部署需求调整路径与参数。

### 后端镜像（Spring Boot）
- 基础镜像：eclipse-temurin:17-jre
- 多阶段构建：
  - 构建阶段：安装JDK 17与Maven，拉取依赖并执行mvn package
  - 运行阶段：仅复制JAR与必要的运行时库
- 环境变量：SERVER_PORT、DB_URL、DB_USERNAME、DB_PASSWORD
- JVM参数：-XX:+UseZGC -Xms256m -Xmx512m -XX:MaxMetaspaceSize=256m -XX:+UseContainerSupport -XX:+ExitOnOutOfMemoryError
- 健康检查：HTTP探针检测端口是否响应

```dockerfile
# 构建阶段
FROM eclipse-temurin:17-jdk AS builder
WORKDIR /app
COPY backend/pom.xml ./
COPY backend/api/pom.xml ./api/
COPY backend/business/pom.xml ./business/
COPY backend/domain/pom.xml ./domain/
COPY backend/framework/pom.xml ./framework/
RUN mvn dependency:go-offline -pl api -am
COPY backend .
RUN mvn -B clean package -DskipTests

# 运行阶段
FROM eclipse-temurin:17-jre
WORKDIR /app
COPY --from=builder /app/api/target/*.jar app.jar
ENV SERVER_PORT=8080 \
    DB_URL=jdbc:mysql://localhost:3306/scaffold_db?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC \
    DB_USERNAME=root \
    DB_PASSWORD=
EXPOSE ${SERVER_PORT}
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 CMD curl -f http://localhost:${SERVER_PORT}/actuator/health || exit 1
ENTRYPOINT ["java", "-XX:+UseZGC", "-Xms256m", "-Xmx512m", "-XX:MaxMetaspaceSize=256m", "-XX:+UseContainerSupport", "-XX:+ExitOnOutOfMemoryError", "-jar", "/app/app.jar"]
```

说明要点
- 分层缓存：先复制pom.xml再复制源码，利用Maven依赖缓存加速
- 跳过测试：-DskipTests减少构建时间
- 健康检查：使用Actuator健康端点（需引入spring-boot-starter-actuator）
- JVM参数：根据容器内存限制调整堆大小，启用容器感知与OOM退出

章节来源
- [backend/pom.xml:1-130](file://backend/pom.xml#L1-L130)
- [backend/api/src/main/resources/application.yml:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)

### 前端镜像（Nginx）
- 基础镜像：nginx:alpine
- 静态资源：复制web/dist到/usr/share/nginx/html
- 反向代理：/api转发至后端服务（如springboot:8080）
- 端口：80

```dockerfile
FROM node:20-alpine AS frontend-builder
WORKDIR /app
COPY web/package.json web/package-lock.json ./
RUN npm install
COPY web .
RUN npm run build

FROM nginx:alpine
COPY --from=frontend-builder /app/dist /usr/share/nginx/html
COPY nginx.conf /etc/nginx/conf.d/default.conf
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
```

说明要点
- 依赖缓存：先复制package.json再复制源码，提高缓存命中率
- 反向代理：在nginx.conf中将/api转发到后端服务
- 静态资源：确保dist目录包含index.html与静态文件

章节来源
- [web/package.json:1-26](file://web/package.json#L1-L26)
- [web/vite.config.ts:1-18](file://web/vite.config.ts#L1-L18)

### Nginx反向代理配置（nginx.conf）
- 将/api请求转发到后端服务
- 其余请求返回静态资源
- 支持浏览器刷新路由（history模式）

```nginx
server {
    listen 80;
    server_name _;

    location /api {
        proxy_pass http://springboot:8080;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    location / {
        root /usr/share/nginx/html;
        index index.html;
        try_files $uri $uri/ /index.html;
    }
}
```

说明要点
- 代理头：保留原始Host与客户端IP信息
- 路由回退：对SPA路由进行回退处理

章节来源
- [web/vite.config.ts:1-18](file://web/vite.config.ts#L1-18)

### 构建与运行命令
- 构建后端镜像：docker build -t scaffold-backend:latest -f Dockerfile.backend .
- 构建前端镜像：docker build -t scaffold-web:latest -f Dockerfile.web .
- 运行后端：docker run -d -p 8080:8080 --env-file .env scaffold-backend:latest
- 运行前端：docker run -d -p 80:80 scaffold-web:latest

章节来源
- [backend/api/src/main/resources/application.yml:1-15](file://backend/api/src/main/resources/application.yml#L1-15)
- [web/package.json:1-26](file://web/package.json#L1-26)

### 最佳实践清单
- 使用jre基础镜像，避免携带JDK
- 多阶段构建分离构建与运行环境
- 分层缓存依赖，减少构建时间
- 仅暴露必要端口，禁用调试端口
- 使用非root用户运行容器
- 定期更新基础镜像与安全补丁
- 在CI中复用相同基础镜像与工具链

[本节为通用指导，不直接分析具体文件]