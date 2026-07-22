---
kind: logging_system
name: 日志系统 — SLF4J + Spring Boot 默认 Logback，通过 Checkstyle/ArchUnit 强制规范
category: logging_system
scope:
    - '**'
source_files:
    - backend/pom.xml
    - backend/api/src/main/resources/application.yml
    - backend/config/checkstyle/checkstyle.xml
    - backend/backend-test/src/test/java/com/scaffold/architecture/CodeQualityTest.java
---

## 1. 使用的框架与工具
- 后端基于 Spring Boot 3.2（`spring-boot-starter-parent`），默认集成 **SLF4J + Logback**，无需额外引入依赖。
- 未自定义 `logback-spring.xml` / `application.yml` 中的 logging 配置，全部使用 Spring Boot 默认行为。
- 前端为 React SPA，未发现专门的浏览器端日志框架或集中式日志收集逻辑。

## 2. 关键文件与位置
- `backend/pom.xml`：聚合根，声明 Spring Boot 父工程，间接带来 SLF4J/Logback 依赖。
- `backend/api/src/main/resources/application.yml`：应用配置入口，当前仅包含 server、datasource、mybatis，无 logging 相关属性。
- `backend/config/checkstyle/checkstyle.xml`：Checkstyle 规则中明确禁止 `System.out.println` 与 `e.printStackTrace()`，并提示改用 SLF4J Logger。
- `backend/backend-test/src/test/java/com/scaffold/architecture/CodeQualityTest.java`：ArchUnit 规则在编译期禁止访问 `java.io.PrintStream`（即禁止 `System.out`/`System.err`）。

## 3. 架构与约定
- **统一日志门面**：所有业务代码必须通过 SLF4J 记录日志，推荐方式包括手动 `LoggerFactory.getLogger(...)` 或使用 Lombok `@Slf4j`（Checkstyle 错误消息中已给出示例）。
- **禁止控制台直写**：Checkstyle 正则 `System\.out\.print` 与 ArchUnit 对 `PrintStream` 的访问检查共同构成“机器强制”约束，违反会在 `mvn verify` 阶段失败。
- **异常处理**：禁止 `e.printStackTrace()`，应改为 `log.error("描述上下文", e)`；同时 Checkstyle 要求空 catch 块至少记录日志或添加注释说明忽略原因。
- **结构化字段/输出格式**：仓库内未定义任何自定义 Logback 配置或结构化日志字段约定，开发者可按需扩展。

## 4. 开发者应遵循的规则
1. **只使用 SLF4J**：不要调用 `System.out` / `System.err` / `e.printStackTrace()`，否则 Checkstyle 与 ArchUnit 会直接报错。
2. **优先使用 Lombok `@Slf4j`**：在类上标注后通过 `log.info/debug/error(...)` 输出，避免样板代码。
3. **异常必须带上下文信息**：`log.error("请求 xxx 失败", e)`，不要吞掉异常也不要用空 catch 块。
4. **如需调整日志级别/格式**：在 `application.yml` 中添加 `logging.level.*` 或引入 `logback-spring.xml` 进行定制，但需确保不破坏现有质量门禁。