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
    - web/package.json
    - web/package-lock.json
---

## 1. 总体架构
Harness 项目采用前后端分离的架构，依赖管理分为两个独立的体系：
- **后端 (Backend)**：基于 **Maven** 的多模块聚合工程，通过父 POM 统一管理版本和依赖。
- **前端 (Web)**：基于 **npm** 的单页应用（SPA），使用 `package.json` 声明依赖，并通过 `package-lock.json` 锁定版本。

## 2. 后端依赖管理 (Maven)
### 核心策略
- **继承 Spring Boot Parent**：根 `pom.xml` 继承 `spring-boot-starter-parent:3.2.0`，利用其内置的 BOM（Bill of Materials）自动管理 Spring 生态及相关第三方库的版本兼容性。
- **集中式版本控制**：在根 POM 的 `<dependencyManagement>` 中定义内部模块（如 `harness-framework`, `harness-domain`）及关键第三方库（如 MyBatis, MySQL Connector）的版本。子模块引用时无需指定版本号，确保全栈版本一致。
- **模块化依赖分层**：
    - `harness-framework`：基础工具类，被所有其他模块依赖。
    - `harness-domain`：数据实体与 Mapper，依赖 framework 和数据库驱动。
    - `harness-component-*`：业务组件，依赖 domain 和 framework。
    - `harness-business`：业务逻辑层，聚合多个 component。
    - `harness-api`：表现层，依赖 business 和 web starter。

### 关键配置
- **Java 版本**：统一使用 Java 17。
- **编码规范**：项目构建源文件编码统一为 UTF-8。

## 3. 前端依赖管理 (npm)
### 核心策略
- **生产与开发分离**：
    - `dependencies`：包含运行时必需的库，如 `react`, `antd` (UI 组件库), `axios` (HTTP 客户端)。
    - `devDependencies`：包含构建时工具，如 `vite`, `typescript`, `@vitejs/plugin-react`。
- **版本锁定**：使用 `package-lock.json` (lockfileVersion 3) 精确锁定每个依赖包的哈希值和解析路径，确保在不同环境下安装完全一致的依赖树。
- **镜像源配置**：从 `package-lock.json` 可见，项目当前配置使用淘宝镜像 (`registry.npmmirror.com`) 加速依赖下载。

## 4. 开发者规范
- **后端新增依赖**：若为通用第三方库，建议在根 POM 的 `<dependencyManagement>` 中声明版本；若为内部模块引用，直接引用 artifactId 即可，严禁在子模块中硬编码版本号。
- **前端新增依赖**：使用 `npm install <package>` 或 `pnpm/yarn` 对应命令添加，提交代码时必须同步提交更新后的 `package-lock.json`。
- **一致性维护**：严禁手动修改 `package-lock.json` 中的 resolved 地址或 integrity 哈希，应通过包管理器命令进行更新。