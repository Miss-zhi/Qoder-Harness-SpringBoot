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
    - backend/component-memory/pom.xml
    - backend/component-user/pom.xml
    - web/package.json
---

## 1. 核心系统与工具
Harness 项目采用前后端分离的依赖管理策略，分别使用 **Maven**（后端 Java）和 **npm/yarn**（前端 React/TypeScript）作为包管理器。

- **后端 (Backend)**：基于 Maven 多模块聚合工程（Multi-module Aggregation）。通过 `pom.xml` 继承 `spring-boot-starter-parent` 实现版本对齐，并利用 `<dependencyManagement>` 统一管理第三方库（如 MyBatis, MySQL Connector）的版本。
- **前端 (Web)**：基于 Node.js 生态，使用 `package.json` 声明生产依赖（React, Ant Design, Axios）与开发依赖（Vite, TypeScript）。

## 2. 关键文件与配置
### 后端依赖结构
- **根 POM (`backend/pom.xml`)**：定义全局属性（Java 17, UTF-8）及公共依赖版本。包含 5 个子模块：`api`, `business`, `domain`, `component-memory`, `component-user`。
- **模块间依赖**：
  - `harness-api` 依赖 `harness-business`。
  - `harness-business` 依赖 `harness-domain` 及两个组件模块。
  - `harness-domain` 负责数据持久化，引入 MyBatis 和 MySQL 驱动。
  - 组件模块（`component-*`）保持轻量，仅依赖 Spring Boot 基础 Starter。

### 前端依赖结构
- **清单文件 (`web/package.json`)**：
  - **核心框架**：`react`, `react-dom`, `react-router-dom`。
  - **UI 组件库**：`antd`, `@ant-design/icons`。
  - **网络请求**：`axios`。
  - **构建工具链**：`vite`, `@vitejs/plugin-react`, `typescript`。

## 3. 架构约定与设计决策
- **分层解耦**：后端通过 Maven 模块物理隔离 API 层、业务逻辑层、领域模型层和独立组件层。这种设计确保了依赖方向的单向性（API -> Business -> Domain/Components），避免了循环依赖。
- **版本集中管控**：后端所有子模块不直接指定第三方库版本，而是从父 POM 继承或通过 `dependencyManagement` 统一约束，确保全栈依赖的一致性。
- **私有化与隔离**：前端 `package.json` 中设置 `"private": true`，防止意外发布到公共 npm 仓库。

## 4. 开发者规范
- **后端开发**：新增第三方库时，应在根 `pom.xml` 的 `<dependencyManagement>` 中声明版本，子模块引用时省略 `<version>` 标签。
- **前端开发**：优先使用 `npm install` 或 `yarn add` 更新依赖，并确保 `node_modules` 已加入 `.gitignore`（虽未在树中显示，但为标准实践）。
- **模块边界**：严禁在 `component-*` 模块中引入业务逻辑相关的依赖，保持组件的通用性和独立性。