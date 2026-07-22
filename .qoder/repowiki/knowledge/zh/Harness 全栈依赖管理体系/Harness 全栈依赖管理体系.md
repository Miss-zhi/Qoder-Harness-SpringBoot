---
kind: dependency_management
name: Harness 全栈依赖管理体系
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
---

## 1. 核心系统与工具
本项目采用前后端分离的依赖管理策略，分别使用 **Maven**（后端 Java）和 **npm**（前端 React/TypeScript）作为包管理器。

- **后端 (Backend)**：基于 Maven 多模块聚合工程（groupId `com.scaffold`）。通过父 `pom.xml` 继承 `spring-boot-starter-parent:3.2.0` 实现版本对齐，并利用 `<dependencyManagement>` 统一管理内部模块与第三方库（MyBatis、MySQL Connector）的版本。
- **前端 (Web)**：基于 Node.js 生态，使用 `package.json` 声明生产依赖（React、Ant Design、Axios、React Router）与开发依赖（Vite、TypeScript、@vitejs/plugin-react、类型声明）。

## 2. 关键文件与配置
### 后端依赖结构
- **根 POM (`backend/pom.xml`)**：定义全局属性（Java 17、UTF-8）、Spring Boot 父工程及质量工具版本（ArchUnit / Checkstyle / JaCoCo）。聚合 6 个子模块：`api`、`business`、`framework`、`domain`、`business-test`、`backend-test`。
- **模块间依赖**：
  - `scaffold-api` 依赖 `scaffold-framework` 与 `scaffold-business`，并引入 `spring-boot-starter-web`。
  - `scaffold-business` 依赖 `scaffold-framework` 与 `scaffold-domain`。
  - `scaffold-domain` 依赖 `scaffold-framework`，并引入 MyBatis 与 MySQL 驱动（runtime）。
  - `scaffold-framework` 为纯 JDK 工具类库，**无任何外部依赖**。

### 前端依赖结构
- **清单文件 (`web/package.json`，name `scaffold-web`)**：
  - **核心框架**：`react`、`react-dom`、`react-router-dom`。
  - **UI 组件库**：`antd`、`@ant-design/icons`。
  - **网络请求**：`axios`。
  - **构建工具链**：`vite`、`@vitejs/plugin-react`、`typescript`。

## 3. 架构约定与设计决策
- **分层解耦**：后端通过 Maven 模块物理隔离 API 层、业务层、领域层与框架层，依赖方向单向（`api → business → domain → framework`），避免循环依赖，并由 `backend-test` 的 ArchUnit 测试强制校验。
- **版本集中管控**：子模块不直接指定第三方库版本，而是从父 POM 继承或通过 `<dependencyManagement>` 统一约束；质量工具版本也集中在父 POM `<properties>` 中管理。
- **私有化与隔离**：前端 `package.json` 设置 `"private": true`，防止意外发布到公共 npm 仓库。

## 4. 开发者规范
- **后端开发**：新增第三方库时，应在根 `pom.xml` 的 `<dependencyManagement>` 中声明版本，子模块引用时省略 `<version>` 标签。
- **前端开发**：优先使用 `npm install` 更新依赖，并确保 `node_modules` 已加入 `.gitignore`。
- **模块边界**：严禁在 `framework` 模块中引入业务或框架相关依赖，保持其零外部依赖的通用性与独立性。
