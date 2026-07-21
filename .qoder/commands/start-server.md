---
name: Start Server
description: 启动后端 Spring Boot 服务
---
执行以下命令启动后端服务（包含依赖模块编译）：

```bash
cd backend && mvn install -D"maven.test.skip=true" -q && cd api && mvn spring-boot:run
```

> **说明**：`-D"maven.test.skip=true"` 跳过测试模块编译（避免 backend-test 等模块因缺少 api 包而失败）；`-q` 静默模式减少日志；先 `install` 确保子模块依赖已编译，再进入 `api` 子模块执行 `spring-boot:run`（避免父 pom 无主类问题）。
