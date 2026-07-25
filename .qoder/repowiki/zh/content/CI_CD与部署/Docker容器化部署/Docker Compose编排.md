# Docker Compose编排

<cite>
**本文引用的文件**
- [backend/api/src/main/resources/application.yml](file://backend/api/src/main/resources/application.yml)
- [backend/pom.xml](file://backend/pom.xml)
- [backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java)
- [web/package.json](file://web/package.json)
- [web/vite.config.ts](file://web/vite.config.ts)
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
10. [附录：完整编排示例与最佳实践](#附录完整编排示例与最佳实践)

## 简介
本文件面向使用 Docker Compose 编排多服务应用的团队，围绕 Spring Boot 后端、MySQL 数据库、Redis 缓存与 Nginx 反向代理的容器化部署，提供从网络通信、数据卷挂载、环境变量配置到健康检查、重启策略、资源限制以及开发/生产环境差异化的完整指导。文档结合仓库中现有配置（Spring Boot 应用端口与数据库连接、CI 中的 MySQL 服务与健康检查、前端 Vite 代理等）给出可落地的编排方案与最佳实践。

## 项目结构
仓库包含前后端两个主要部分：
- 后端：基于 Spring Boot 的多模块 Maven 工程，应用入口类位于 backend/api 模块，配置文件 application.yml 定义了服务端口与数据库连接参数。
- 前端：基于 React + Vite 的单页应用，package.json 定义构建脚本，vite.config.ts 配置了开发时代理到后端 API。

```mermaid
graph TB
subgraph "后端"
A["Spring Boot 应用<br/>ScaffoldApplication"] --> B["application.yml<br/>端口/数据源"]
A --> C["Maven 聚合工程<br/>pom.xml"]
end
subgraph "前端"
D["Vite 开发服务器<br/>vite.config.ts"] --> E["React 应用<br/>package.json"]
end
subgraph "基础设施"
F["MySQL 容器"]
G["Redis 容器"]
H["Nginx 反向代理"]
end
D --> |HTTP /api 代理| A
A --> |JDBC| F
A --> |缓存| G
H --> |静态资源/反向代理| D
H --> |API 转发| A
```

图表来源
- [backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java:1-19](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java#L1-L19)
- [backend/api/src/main/resources/application.yml:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)
- [backend/pom.xml:1-130](file://backend/pom.xml#L1-L130)
- [web/package.json:1-26](file://web/package.json#L1-L26)
- [web/vite.config.ts:1-18](file://web/vite.config.ts#L1-L18)

章节来源
- [backend/api/src/main/resources/application.yml:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)
- [backend/pom.xml:1-130](file://backend/pom.xml#L1-L130)
- [web/package.json:1-26](file://web/package.json#L1-L26)
- [web/vite.config.ts:1-18](file://web/vite.config.ts#L1-L18)

## 核心组件
- Spring Boot 应用
  - 启动类：ScaffoldApplication，扫描多个包并启用 MyBatis Mapper。
  - 配置：application.yml 暴露 SERVER_PORT、DB_URL、DB_USERNAME、DB_PASSWORD 等环境变量。
- 数据库
  - MySQL 8.0：通过 JDBC 驱动连接，建议持久化数据卷。
- 缓存
  - Redis：用于会话或热点数据缓存，建议独立网络与数据卷。
- 反向代理
  - Nginx：对外暴露 80/443，将静态资源与 API 请求分发到前端与后端。
- 前端
  - Vite 开发服务器：本地开发时将 /api 代理至后端 8080。
  - 构建产物：由 Nginx 托管静态资源。

章节来源
- [backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java:1-19](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java#L1-L19)
- [backend/api/src/main/resources/application.yml:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)
- [web/vite.config.ts:1-18](file://web/vite.config.ts#L1-L18)

## 架构总览
下图展示典型的多服务编排拓扑：浏览器访问 Nginx，Nginx 将静态资源返回给浏览器，并将 /api 请求转发到 Spring Boot；后端通过 JDBC 访问 MySQL，并通过 Redis 做缓存。

```mermaid
graph TB
Client["浏览器"] --> Nginx["Nginx<br/>80/443"]
Nginx --> WebStatic["静态资源<br/>前端构建产物"]
Nginx --> API["Spring Boot API<br/>8080"]
API --> DB["MySQL 8.0<br/>3306"]
API --> Cache["Redis<br/>6379"]
```

图表来源
- [backend/api/src/main/resources/application.yml:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)
- [web/vite.config.ts:1-18](file://web/vite.config.ts#L1-L18)

## 详细组件分析

### Spring Boot 后端服务
- 启动与扫描：应用入口类指定基础包扫描范围与 MyBatis Mapper 扫描路径。
- 配置项：端口与数据库连接均通过环境变量注入，便于在 Compose 中灵活配置。
- 构建产物：Maven 聚合工程，最终打包为可执行 JAR，供容器运行。

```mermaid
classDiagram
class ScaffoldApplication {
+main(args)
}
class ApplicationConfig {
+server.port
+spring.datasource.url
+spring.datasource.username
+spring.datasource.password
}
class DataSource {
+driver-class-name
+url
+username
+password
}
ScaffoldApplication --> ApplicationConfig : "读取配置"
ApplicationConfig --> DataSource : "初始化连接池"
```

图表来源
- [backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java:1-19](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java#L1-L19)
- [backend/api/src/main/resources/application.yml:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)
- [backend/pom.xml:1-130](file://backend/pom.xml#L1-L130)

章节来源
- [backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java:1-19](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java#L1-L19)
- [backend/api/src/main/resources/application.yml:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)
- [backend/pom.xml:1-130](file://backend/pom.xml#L1-L130)

### MySQL 数据库服务
- 镜像与版本：建议使用 mysql:8.0。
- 环境变量：设置 root 密码、初始库名等。
- 数据持久化：通过命名卷或绑定挂载保存数据目录。
- 健康检查：参考 CI 中对 MySQL 的健康检查方式，使用 mysqladmin ping 命令。

章节来源
- [.github/workflows/ci.yml:21-32](file://.github/workflows/ci.yml#L21-L32)

### Redis 缓存服务
- 镜像与版本：建议使用 redis:7-alpine。
- 数据持久化：可选开启 AOF/RDB 并挂载数据卷。
- 网络隔离：与后端在同一自定义网络下，避免暴露外部端口。

章节来源
- [无直接源码引用]

### Nginx 反向代理
- 职责：对外暴露 80/443，静态资源直出，/api 请求转发到后端。
- 配置要点：upstream 指向后端服务名，location 规则区分静态资源与 API。
- 安全：建议启用 HTTPS 与必要的请求头。

章节来源
- [无直接源码引用]

### 前端开发与构建
- 开发模式：Vite 开发服务器监听 3000，并将 /api 代理到后端 8080。
- 构建产物：npm run build 生成静态资源，由 Nginx 托管。
- 环境变量：可通过构建期变量控制 API 地址。

章节来源
- [web/package.json:1-26](file://web/package.json#L1-L26)
- [web/vite.config.ts:1-18](file://web/vite.config.ts#L1-L18)

## 依赖关系分析
- 后端依赖 MySQL 与 Redis，通过环境变量注入连接信息。
- 前端在开发阶段依赖后端 API，在生产阶段通过 Nginx 统一入口访问。
- Compose 网络确保服务间通过服务名互相发现。

```mermaid
graph LR
Frontend["前端(Vite/Nginx)"] --> Nginx["Nginx"]
Nginx --> Backend["Spring Boot"]
Backend --> MySQL["MySQL"]
Backend --> Redis["Redis"]
```

图表来源
- [web/vite.config.ts:1-18](file://web/vite.config.ts#L1-L18)
- [backend/api/src/main/resources/application.yml:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)

章节来源
- [web/vite.config.ts:1-18](file://web/vite.config.ts#L1-L18)
- [backend/api/src/main/resources/application.yml:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)

## 性能考虑
- 连接池与超时：合理配置 HikariCP 连接池大小、查询超时与重试策略。
- 缓存命中率：对热点接口增加 Redis 缓存，注意缓存一致性。
- 静态资源优化：前端开启 gzip/brotli，CDN 加速静态资源。
- 资源限制：为各容器设置 CPU/内存上限，防止单点占用过多资源。
- 健康检查：为关键服务配置健康检查，提升自愈能力。

[本节为通用建议，不直接分析具体文件]

## 故障排查指南
- 后端无法连接数据库
  - 检查环境变量 DB_URL、DB_USERNAME、DB_PASSWORD 是否正确。
  - 确认 MySQL 服务已就绪且端口可达。
  - 查看后端日志与数据库错误日志。
- 缓存不可用
  - 检查 Redis 服务状态与网络连通性。
  - 确认客户端连接参数与认证配置。
- 前端无法访问 API
  - 开发环境检查 Vite 代理配置与后端端口。
  - 生产环境检查 Nginx 反向代理规则与后端服务名解析。
- 健康检查失败
  - 参考 CI 中的健康检查命令，验证服务健康探针是否生效。

章节来源
- [backend/api/src/main/resources/application.yml:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)
- [.github/workflows/ci.yml:21-32](file://.github/workflows/ci.yml#L21-L32)

## 结论
通过 Docker Compose 将 Spring Boot、MySQL、Redis 与 Nginx 进行统一编排，可实现开发、测试与生产环境的一致性。借助环境变量、数据卷、健康检查与资源限制，能够显著提升系统的可维护性与稳定性。建议在 CI/CD 中复用相同的编排策略，确保端到端质量门控。

[本节为总结，不直接分析具体文件]

## 附录：完整编排示例与最佳实践

### 多服务编排示例（docker-compose.yml）
- 服务清单
  - api：Spring Boot 后端，映射 8080，依赖 MySQL 与 Redis。
  - db：MySQL 8.0，持久化数据卷，健康检查。
  - cache：Redis，可选持久化。
  - web：Nginx，静态资源与反向代理。
- 网络与卷
  - 自定义网络 app-network 保证服务间通信。
  - 命名卷 db-data 持久化 MySQL 数据。
- 环境变量
  - 后端通过环境变量注入 SERVER_PORT、DB_*、REDIS_* 等。
  - 数据库通过 MYSQL_ROOT_PASSWORD、MYSQL_DATABASE 等初始化。
- 健康检查与重启策略
  - 为 db 配置健康检查命令与间隔。
  - 所有服务设置 restart: unless-stopped。
- 资源限制
  - 为各服务设置 mem_limit/cpu_shares 或 deploy.resources（视 Compose 版本）。

章节来源
- [backend/api/src/main/resources/application.yml:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)
- [.github/workflows/ci.yml:21-32](file://.github/workflows/ci.yml#L21-L32)

### 开发环境与生产环境的差异化配置管理
- 开发环境
  - 使用 docker-compose.dev.yml 覆盖默认配置，如关闭严格校验、开启调试端口、使用宿主机网络等。
  - 前端 Vite 开发服务器保留热重载与代理。
- 生产环境
  - 使用 docker-compose.prod.yml 覆盖默认配置，如启用 HTTPS、限制资源、关闭调试、启用日志收集。
  - 敏感信息通过 .env 文件或密钥管理服务注入。
- 共享配置
  - 将公共配置放入 docker-compose.yml，按环境覆盖差异项。

章节来源
- [web/vite.config.ts:1-18](file://web/vite.config.ts#L1-L18)

### 健康检查与重启策略
- 健康检查
  - MySQL：使用 mysqladmin ping 命令检测可用性。
  - Redis：使用 redis-cli ping 命令检测。
  - 后端：提供 /actuator/health 或自定义健康端点。
- 重启策略
  - 推荐 restart: unless-stopped，确保服务异常后自动恢复。
  - 对于一次性任务可使用 depends_on 与服务就绪条件。

章节来源
- [.github/workflows/ci.yml:21-32](file://.github/workflows/ci.yml#L21-L32)

### 数据卷挂载与备份
- 数据卷
  - MySQL：/var/lib/mysql 挂载到 db-data。
  - Redis：/data 挂载到 redis-data（如需持久化）。
- 备份策略
  - 定期导出 MySQL 数据与 Redis RDB/AOF 文件。
  - 将备份文件上传至对象存储或异地备份。

章节来源
- [无直接源码引用]

### 网络通信与安全
- 网络
  - 使用自定义网络隔离服务，仅暴露必要端口。
  - 后端与数据库/缓存之间通过服务名通信。
- 安全
  - 最小权限原则：数据库账号仅授予必要权限。
  - 传输加密：生产环境启用 TLS，内部通信使用内网。

章节来源
- [无直接源码引用]

### 前端与反向代理集成
- 开发模式
  - Vite 将 /api 代理到后端 8080，便于本地联调。
- 生产模式
  - Nginx 将 /api 转发到后端服务，静态资源由 Nginx 直接返回。
  - 配置跨域与缓存策略，提升用户体验。

章节来源
- [web/vite.config.ts:1-18](file://web/vite.config.ts#L1-L18)

### 常见排错流程
```mermaid
flowchart TD
Start(["开始"]) --> CheckEnv["检查环境变量与配置"]
CheckEnv --> EnvOK{"配置正确?"}
EnvOK --> |否| FixEnv["修正环境变量/配置"]
EnvOK --> |是| CheckNet["检查服务网络连通性"]
CheckNet --> NetOK{"网络正常?"}
NetOK --> |否| FixNet["修复网络/端口映射"]
NetOK --> |是| CheckHealth["检查健康探针"]
CheckHealth --> HealthOK{"健康检查通过?"}
HealthOK --> |否| InspectLogs["查看服务日志"]
HealthOK --> |是| End(["结束"])
FixEnv --> CheckNet
FixNet --> CheckHealth
InspectLogs --> End
```

[该流程图用于概念性说明，不直接映射具体代码文件]