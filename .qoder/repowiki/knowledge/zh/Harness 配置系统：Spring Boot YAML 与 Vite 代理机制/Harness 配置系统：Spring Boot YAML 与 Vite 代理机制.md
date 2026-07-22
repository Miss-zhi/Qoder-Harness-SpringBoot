---
kind: configuration_system
name: Harness 配置系统：Spring Boot YAML 与 Vite 代理机制
category: configuration_system
scope:
    - '**'
source_files:
    - backend/api/src/main/resources/application.yml
    - web/vite.config.ts
    - backend/pom.xml
    - web/src/infra/http.ts
---

## 1. 核心系统与工具
Harness 采用前后端分离的标准化配置方案：
- **后端**：基于 **Spring Boot** 框架，使用 `application.yml` 进行声明式配置。依赖管理通过 Maven 父工程（Parent POM）统一版本控制。
- **前端**：基于 **Vite** 构建工具，利用 `vite.config.ts` 处理开发环境代理及端口映射。

## 2. 关键配置文件
- `backend/api/src/main/resources/application.yml`：后端核心配置，定义了服务端口、MySQL 数据源连接信息及 MyBatis 映射规则。
- `web/vite.config.ts`：前端开发服务器配置，包含端口设置及 API 请求转发逻辑。
- `backend/pom.xml`：聚合工程根配置，统一管理 Spring Boot Starter 及第三方库版本。

## 3. 架构与约定
- **分层配置隔离**：配置仅存在于入口模块（`api`），业务层（`business`）、领域层（`domain`）和框架层（`framework`）不直接持有运行时配置，遵循“配置下沉”原则。
- **开发环境代理**：前端通过 Vite Proxy 将 `/api` 路径的请求透明转发至后端 `8080` 端口，解决了跨域问题并模拟了生产环境的接口路径。
- **硬编码现状**：目前数据库凭证（用户名 `ry` / 密码 `password`）及连接地址（库 `scaffold_db`）直接写在 `application.yml` 中，尚未引入环境变量占位符或外部配置中心。

## 4. 开发者规范
- **后端扩展**：新增配置项应优先在 `application.yml` 中定义，并通过 `@ConfigurationProperties` 绑定到 Java 类，避免在代码中硬编码常量。
- **前端调用**：所有 HTTP 请求必须通过 `src/infra/http.ts` 封装的 Axios 实例发起，确保 baseURL 与 Vite 代理配置保持一致。
- **敏感信息管理**：在正式部署前，应将 `application.yml` 中的数据库密码等敏感信息替换为环境变量引用（如 `${DB_PASSWORD}`）。