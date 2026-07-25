---
kind: dependency_management
name: 前后端依赖管理：Maven 多模块 + npm 锁定文件
category: dependency_management
scope:
    - '**'
source_files:
    - backend/pom.xml
    - backend/api/pom.xml
    - backend/business/pom.xml
    - backend/domain/pom.xml
    - backend/framework/pom.xml
    - web/package.json
    - web/package-lock.json
---

## 1. 使用的系统与工具
- **后端（Java/Spring Boot）**：使用 Maven 作为构建与依赖管理工具，采用 `spring-boot-starter-parent` 作为父 POM，通过 `<dependencyManagement>` 集中声明第三方库版本。
- **前端（React/Vite）**：使用 npm 作为包管理器，通过 `package.json` 声明依赖，并通过 `package-lock.json` 锁定精确版本，保证构建可重现。

## 2. 关键文件与位置
- 后端聚合根：`backend/pom.xml`（定义 Java 17、Spring Boot 3.2.0、MyBatis、MySQL、ArchUnit、Checkstyle、JaCoCo 等统一版本）
- 子模块 POM：`backend/api/pom.xml`、`backend/business/pom.xml`、`backend/domain/pom.xml`、`backend/framework/pom.xml`（仅声明自身依赖，版本由父 POM 的 `<dependencyManagement>` 统一管理）
- 前端依赖声明：`web/package.json`（dependencies / devDependencies 分离）
- 前端依赖锁定：`web/package-lock.json`（lockfileVersion 3，记录每个包的精确版本与 integrity hash）

## 3. 架构与约定
- **Maven 多模块分层**：`framework`（纯 JDK 工具类，无外部依赖）→ `domain`（依赖 framework + MyBatis/MySQL runtime）→ `business`（依赖 framework + domain + spring-boot-starter）→ `api`（依赖 framework + business + spring-boot-starter-web），形成单向依赖链，避免循环依赖。
- **版本集中管理**：所有第三方库版本在 `backend/pom.xml` 的 `<properties>` 中统一定义（如 `mybatis-spring-boot.version`、`mysql-connector.version`、`archunit.version`、`checkstyle.version`、`jacoco.version`），子模块通过 `${project.version}` 引用内部模块版本，无需重复声明版本号。
- **插件与质量门禁集成**：Checkstyle 绑定到 `verify` 阶段并 `failsOnError=true`；JaCoCo 在各模块 `prepare-agent` 采集覆盖率，最终在 `coverage` 聚合模块执行阈值检查（≥85%）。
- **npm 依赖锁定**：`package-lock.json` 已提交至仓库，确保团队成员与 CI 安装完全一致的依赖树，避免“在我机器上能跑”的问题。
- **私有仓库/镜像**：从 `package-lock.json` 可见默认解析源为 `https://registry.npmmirror.com`（阿里云镜像），后端未显式配置私有 Maven 仓库，依赖均从中央仓库拉取。

## 4. 开发者应遵循的规则
- **新增/升级后端依赖**：一律在 `backend/pom.xml` 的 `<properties>` 中定义版本，并在 `<dependencyManagement>` 中声明，子模块仅写 `<groupId><artifactId>`，不写 `<version>`。
- **内部模块依赖**：引用 `scaffold-framework`、`scaffold-domain`、`scaffold-business` 时不要指定版本，由父 POM 的 `${project.version}` 统一管控。
- **禁止在子模块覆盖父 POM 版本**：不要在子模块的 `<dependencies>` 中重复声明已在父 POM 管理的第三方库版本，避免版本漂移。
- **前端依赖更新**：通过 `npm install <pkg>@<version>` 更新后必须提交 `package-lock.json`，不得手动编辑该文件。
- **CI 一致性**：CI 工作流（`.github/workflows/ci.yml`）应在 `backend` 目录下执行 `mvn`，并使用 `web/package-lock.json` 进行前端构建，确保依赖来源与本地一致。
- **测试依赖隔离**：`spring-boot-starter-test`、`archunit`、`checkstyle` 等仅用于测试或构建阶段的依赖，应明确设置 `<scope>test</scope>` 或通过插件引入，避免污染运行时依赖。