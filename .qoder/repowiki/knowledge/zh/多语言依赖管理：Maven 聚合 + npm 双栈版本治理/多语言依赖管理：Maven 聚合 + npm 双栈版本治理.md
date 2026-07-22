---
kind: dependency_management
name: 多语言依赖管理：Maven 聚合 + npm 双栈版本治理
category: dependency_management
scope:
    - '**'
source_files:
    - backend/pom.xml
    - backend/api/pom.xml
    - backend/domain/pom.xml
    - web/package.json
---

本仓库采用前后端分离的双栈依赖管理策略，后端基于 Maven 多模块聚合工程统一管控第三方库与内部模块版本，前端使用 npm（package.json）声明式管理。

## 后端（Maven 多模块）
- **聚合根** `backend/pom.xml` 继承 `spring-boot-starter-parent:3.2.0`，通过 `<dependencyManagement>` 集中声明所有共享依赖的版本号，包括 MyBatis、MySQL Connector、ArchUnit、Checkstyle、JaCoCo 等；子模块仅声明 groupId/artifactId，不写 version。
- **内部模块版本**：`scaffold-framework`、`scaffold-domain` 等内部模块在 `dependencyManagement` 中以 `${project.version}` 引用聚合根版本，保证跨模块版本一致。
- **子模块约定**：各子模块 pom（如 `api/pom.xml`、`domain/pom.xml`）均通过 `<parent>` 指向聚合根，且对内部模块依赖省略版本号，对外部依赖也尽量复用父 POM 的 BOM/properties。
- **质量工具绑定**：Checkstyle 与 JaCoCo 插件在聚合根 `<build><plugins>` 中统一配置并绑定到 `verify` 阶段，作为 L2 质量门禁的一部分。
- **无私有仓库/镜像配置**：当前未显式配置 `<repositories>` 或 Nexus/Artifactory，默认使用 Maven Central。

## 前端（npm）
- **声明式依赖**：`web/package.json` 以 `dependencies`/`devDependencies` 列出 React、Ant Design、Axios、Vite、TypeScript 等包，全部使用语义化版本范围（`^x.y.z`），由 npm/yarn/pnpm 解析具体版本。
- **无 lockfile 提交**：仓库未包含 `package-lock.json`/`yarn.lock`/`pnpm-lock.yaml`，版本锁定由安装时生成，未在源码中固化。
- **无私有 registry 配置**：未发现 `.npmrc` 或 registry 覆盖，默认走公共 npm 源。

## 开发者应遵循的规则
1. 新增后端第三方依赖时，先在 `backend/pom.xml` 的 `<properties>` 定义版本号，再在 `<dependencyManagement>` 注册，子模块引用时不写 version。
2. 新增内部模块依赖时，同样在聚合根的 `<dependencyManagement>` 中声明，确保全仓版本唯一。
3. 前端新增包直接编辑 `web/package.json`，建议配合 CI 中的 `npm ci` 行为，后续可考虑将 lockfile 纳入版本控制以保证构建可重现。
4. 如需引入私有仓库（Nexus/Artifactory），应在后端 `settings.xml` 或 `pom.xml` 的 `<repositories>` 中配置，在前端通过 `.npmrc` 指定 `registry`。