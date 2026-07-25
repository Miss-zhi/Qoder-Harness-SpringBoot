---
kind: logging_system
name: 日志系统 — SLF4J 强制规范与前后端日志实践
category: logging_system
scope:
    - '**'
source_files:
    - backend/backend-test/src/test/java/com/scaffold/architecture/CodeQualityTest.java
    - backend/api/src/main/resources/application.yml
    - web/src/infra/http.ts
    - backend/pom.xml
---

该脚手架模板在后端采用 Spring Boot 3.2 + SLF4J 作为统一日志门面，通过 ArchUnit 架构测试强制禁止使用 `System.out` / `System.err`，要求所有日志输出必须走 SLF4J。前端则直接使用浏览器原生 `console.error` 进行错误输出，尚未引入结构化日志框架（如 winston、pino 等）。

**后端日志规范**
- 日志门面：SLF4J（由 Spring Boot Starter Parent 默认引入 logback 实现）
- 强制约束：`backend-test` 模块中的 `CodeQualityTest.no_sysout_syserr()` 通过 ArchUnit 扫描所有非测试类，禁止访问 `java.io.PrintStream`，违反即导致 `mvn verify` 失败
- 配置入口：`application.yml` 中未显式配置 logging，依赖 Spring Boot 默认 logback 行为
- 参考规则文件路径：`.qoder/rules/java-api-logging.mdc`（当前 `.qoder` 目录为空，规则文件尚未落地）

**前端日志实践**
- 位置：`web/src/infra/http.ts` 的 axios 响应拦截器中使用 `console.error` 输出 API 错误信息
- 格式：简单字符串拼接，无结构化字段、无级别区分、无统一封装
- 现状：仅用于开发调试，生产环境未做日志收集或上报

**开发者应遵循的规则**
1. 后端严禁 `System.out.println` / `System.err.println`，必须使用 SLF4J Logger
2. 日志级别应按语义划分（debug/info/warn/error），避免全量 info 输出
3. 关键业务操作需记录结构化上下文（请求ID、用户ID、操作对象等）
4. 前端错误日志建议统一封装到 `infra/logger.ts`，并接入错误上报服务
5. 敏感信息（密码、密钥、Token）不得写入日志