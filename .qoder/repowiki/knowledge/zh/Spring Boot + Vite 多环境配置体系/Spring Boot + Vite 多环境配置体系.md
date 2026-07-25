---
kind: configuration_system
name: Spring Boot + Vite 多环境配置体系
category: configuration_system
scope:
    - '**'
source_files:
    - backend/api/src/main/resources/application.yml
    - backend/business-test/src/test/resources/application.yml
    - backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java
    - web/vite.config.ts
    - web/src/infra/http.ts
    - backend/pom.xml
---

该脚手架采用前后端分离架构，后端基于 Spring Boot 3.2.0，前端基于 Vite + React，各自拥有独立的配置系统。

**后端配置（Spring Boot）**
- 核心配置文件位于 `backend/api/src/main/resources/application.yml`，使用 Spring Boot 默认的配置加载机制。
- 所有敏感和可环境变量通过 `${ENV_VAR:default}` 语法注入，包括：`SERVER_PORT`、`DB_URL`、`DB_USERNAME`、`DB_PASSWORD`。
- MyBatis 配置启用下划线转驼峰映射。
- 测试环境在 `backend/business-test/src/test/resources/application.yml` 中独立配置数据库连接。
- 应用启动类 `ScaffoldApplication.java` 通过 `@SpringBootApplication` 自动装配，未使用自定义 `@ConfigurationProperties` 或 `@Value` 注解，保持配置简洁。
- 未发现多环境 profile 划分（无 `application-dev.yml`、`application-prod.yml`），当前仅单配置文件模式。

**前端配置（Vite）**
- 构建与开发服务器配置集中在 `web/vite.config.ts`，开发端口 3000，通过 proxy 将 `/api` 请求转发至后端 8080 端口。
- HTTP 客户端封装在 `web/src/infra/http.ts`，基于 axios 创建实例，baseURL 固定为 `/api`，统一处理响应拦截器（code=200 时解包 data，否则抛出错误）。
- 前端未使用 `.env` 文件，所有运行时配置硬编码在源码中。

**Maven 聚合配置**
- 根 `backend/pom.xml` 统一管理 Java 17、MyBatis、MySQL、Checkstyle、JaCoCo 等依赖版本。
- Checkstyle 配置路径通过 `${session.executionRootDirectory}/config/checkstyle/checkstyle.xml` 指向聚合根下的共享配置。
- JaCoCo 覆盖率检查集中在 `coverage` 模块执行，阈值 ≥ 85%。

**设计决策与约束**
- 配置与环境变量强绑定，避免硬编码敏感信息。
- 前后端通过 `/api` 前缀约定 API 路由，前端代理与后端服务端口解耦。
- 未引入 Spring Cloud Config、Nacos、Apollo 等集中式配置中心，适合单体部署场景。
- 缺少多环境 profile 管理，生产环境需通过外部环境变量覆盖。