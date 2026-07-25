---
kind: build_system
name: 构建与质量门禁体系（Maven + Vite + GitHub Actions）
category: build_system
scope:
    - '**'
source_files:
    - backend/pom.xml
    - web/package.json
    - .github/workflows/ci.yml
    - backend/config/checkstyle/checkstyle.xml
---

## 1. 构建系统与工具链
- **后端**：基于 Maven 多模块聚合工程，父 POM 继承 `spring-boot-starter-parent:3.2.0`，统一 Java 17、依赖版本管理与插件配置。
- **前端**：基于 Vite + TypeScript + React，通过 `package.json` 的 scripts 提供 `dev` / `build` / `preview` 命令。
- **CI/CD**：GitHub Actions（`.github/workflows/ci.yml`）在 push/PR 到 main/develop 分支时触发，分别执行后端质量检查与前端类型检查+构建。

## 2. 核心文件与职责
- `backend/pom.xml`：聚合根 POM，声明 modules（api、business、framework、domain、business-test、backend-test、coverage），集中管理 MyBatis、MySQL、ArchUnit、Checkstyle、JaCoCo 等依赖与插件。
- `web/package.json`：定义 Node 20 环境下的依赖与脚本，使用 `tsc && vite build` 完成 TS 编译与产物打包。
- `.github/workflows/ci.yml`：定义两个 job——`backend-quality`（JDK 17 + MySQL 8.0 service + `mvn clean verify`）与 `frontend-check`（Node 20 + `npm install` + `tsc --noEmit` + `npm run build`）。
- `backend/config/checkstyle/checkstyle.xml`：Checkstyle 规则文件，被所有子模块共享。

## 3. 架构与约定
- **多模块分层**：`framework`（通用 Result/Tuple）→ `domain`（实体、Mapper）→ `business`（业务实现）→ `api`（Spring Boot 启动与 Controller），测试按 `backend-test`（单元测试 + ArchUnit 架构约束）与 `business-test`（集成测试）拆分。
- **质量门绑定 verify 阶段**：Checkstyle 在 `verify` 阶段执行且 `failsOnError=true`；JaCoCo 在每个子模块 `prepare-agent` + `report`，覆盖率阈值在 `coverage` 聚合模块中统一校验（≥85%）。
- **集成测试隔离**：通过 Failsafe Plugin 仅扫描 `**/*IT.java`，CI 中启动独立 MySQL 8.0 Service 容器并提供 JDBC 环境变量。
- **前端构建流程**：先 `tsc --noEmit` 做纯类型检查，再 `vite build` 生成静态资源，无运行时依赖。

## 4. 开发者应遵循的规则
- 在 `backend/` 目录下执行 `mvn -B clean verify`，确保 Checkstyle、ArchUnit、单元测试、集成测试与覆盖率全部通过。
- 新增代码需满足 Checkstyle 规范（位于 `backend/config/checkstyle/checkstyle.xml`），违反将导致 CI 失败。
- 架构层依赖由 ArchUnit 强制约束（`backend-test/src/test/resources/archunit.properties`），禁止反向依赖。
- 覆盖率门槛 ≥85%，需在 `coverage` 模块或 CI 中验证，单模块报告位于 `target/site/jacoco/`。
- 前端开发使用 `npm run dev`，提交前确保 `npm run build` 成功，TypeScript 类型错误会阻断构建。
- 数据库相关测试必须通过 `DB_URL`、`DB_USERNAME`、`DB_PASSWORD` 环境变量连接 CI 中的 MySQL 服务。