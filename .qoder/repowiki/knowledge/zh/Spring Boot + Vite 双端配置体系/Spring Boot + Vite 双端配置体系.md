---
kind: configuration_system
name: Spring Boot + Vite 双端配置体系
category: configuration_system
scope:
    - '**'
source_files:
    - backend/api/src/main/resources/application.yml
    - backend/business-test/src/test/resources/application.yml
    - backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java
    - web/vite.config.ts
    - web/src/infra/http.ts
---

本仓库采用前后端分离架构，配置系统由后端 Spring Boot 与前端 Vite 两套独立机制组成，无统一的环境变量或配置中心。

## 后端（Spring Boot）
- 配置文件位置：backend/api/src/main/resources/application.yml，测试环境在 backend/business-test/src/test/resources/application.yml。
- 加载方式：通过 ScaffoldApplication.java 上的 @SpringBootApplication 默认加载；未使用 @ConfigurationProperties、@Value、spring.profiles.active 等高级特性，所有配置以扁平 YAML 形式直接声明。
- 当前内容：仅包含服务器端口、MySQL 数据源 URL/用户名/密码以及 MyBatis 驼峰映射开关，属于最小可用模板。
- 脚手架生成：.scaffold/step2.ps1 和 .scaffold/step3.ps1 会在初始化时写入这两个 application.yml，说明该文件是模板产物而非运行时动态生成。
- 约定：数据库地址、账号密码硬编码在模板中，实际部署时应通过外部化配置替换，但项目尚未提供 profile 拆分。

## 前端（Vite + React）
- 构建与开发配置：集中在 web/vite.config.ts，定义开发服务器端口 3000 及 /api 代理到 http://localhost:8080。
- HTTP 客户端配置：web/src/infra/http.ts 基于 Axios 创建实例，baseURL 固定为 /api，并通过响应拦截器统一解包 {code, data, message} 格式的错误处理。
- 环境变量：未发现 .env* 文件或 import.meta.env 的使用，前端不区分 dev/prod 多套配置。

## 设计决策与约束
- 无配置分层（dev/test/prod profile），所有环境差异依赖外部注入或手动修改。
- 无配置校验、无类型安全的 @ConfigurationProperties，新增配置需自行保证命名一致。
- 前后端配置完全割裂，没有共享的 .env 或配置中心方案。
- 脚手架脚本负责生成初始 application.yml，后续演进建议引入 application-{profile}.yml 与 @Profile 进行环境隔离。