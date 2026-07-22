---
kind: dependency_management
name: 依赖管理体系：Maven多模块与npm生态
category: dependency_management
scope:
    - '**'
source_files:
    - backend/pom.xml
    - backend/api/pom.xml
    - backend/domain/pom.xml
    - backend/framework/pom.xml
    - web/package.json
---

## 1. 总体架构
本项目采用前后端分离的架构，依赖管理分为两个独立的体系：
- **后端 (Backend)**：基于 **Maven** 的多模块聚合工程（groupId `com.scaffold`），通过父 POM 统一管理版本和依赖。
- **前端 (Web)**：基于 **npm** 的单页应用（SPA），使用 `package.json` 声明依赖。

## 2. 后端依赖管理 (Maven)
### 核心策略
- **继承 Spring Boot Parent**：根 `pom.xml` 继承 `spring-boot-starter-parent:3.2.0`，利用其内置的 BOM（Bill of Materials）自动管理 Spring 生态及相关第三方库的版本兼容性。
- **集中式版本控制**：在根 POM 的 `<dependencyManagement>` 中定义内部模块（如 `scaffold-framework`、`scaffold-domain`）及关键第三方库（如 MyBatis、MySQL Connector）的版本。子模块引用时无需指定版本号，确保全栈版本一致。
- **模块化依赖分层**：
    - `scaffold-framework`：基础工具类（`Result` / `Tuple2`），零外部依赖，被上层模块依赖。
    - `scaffold-domain`：数据实体与 Mapper，依赖 framework 及数据库驱动。
    - `scaffold-business`：业务逻辑层，依赖 domain 与 framework。
    - `scaffold-api`：表现层，依赖 business、framework 及 web starter。

### 关键配置
- **Java 版本**：统一使用 Java 17。
- **编码规范**：项目构建源文件编码统一为 UTF-8。

## 3. 前端依赖管理 (npm)
### 核心策略
- **生产与开发分离**：
    - `dependencies`：包含运行时必需的库，如 `react`, `antd` (UI 组件库), `axios` (HTTP 客户端)。
    - `devDependencies`：包含构建时工具，如 `vite`, `typescript`, `@vitejs/plugin-react`。
- **版本锁定**：提交 `package-lock.json`（若存在）可精确锁定依赖树，确保不同环境安装一致的依赖版本。
- **依赖声明**：所有依赖版本在 `package.json` 中显式声明（采用 `^` 兼容范围）。

## 4. 开发者规范
- **后端新增依赖**：若为通用第三方库，建议在根 POM 的 `<dependencyManagement>` 中声明版本；若为内部模块引用，直接引用 artifactId 即可，严禁在子模块中硬编码版本号。
- **前端新增依赖**：使用 `npm install <package>` 添加，提交代码时必须同步提交更新后的 `package-lock.json`（若启用）。
- **一致性维护**：严禁手动修改 `package-lock.json` 中的 resolved 地址或 integrity 哈希，应通过包管理器命令进行更新。