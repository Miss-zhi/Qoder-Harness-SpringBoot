# CI/CD与部署

<cite>
**本文引用的文件**   
- [ci.yml](file://.github/workflows/ci.yml)
- [pom.xml（聚合根）](file://backend/pom.xml)
- [api/pom.xml](file://backend/api/pom.xml)
- [application.yml（后端应用配置）](file://backend/api/src/main/resources/application.yml)
- [application.yml（集成测试配置）](file://backend/business-test/src/test/resources/application.yml)
- [checkstyle.xml](file://backend/config/checkstyle/checkstyle.xml)
- [package.json（前端脚本与依赖）](file://web/package.json)
- [vite.config.ts（Vite 构建配置）](file://web/vite.config.ts)
- [index.html（前端入口）](file://web/index.html)
- [Harness-Engineering-开发指南.md](file://Harness-Engineering-开发指南.md)
</cite>

## 更新摘要
**变更内容**   
- 移除了对已删除的 Plus集成.md 和 Actions工作流配置.md 文件的引用
- 更新了CI/CD流程说明，强调当前基于GitHub Actions的单一工作流配置
- 简化了架构描述，突出核心质量门禁组件
- 优化了故障排除指南，聚焦当前实际使用的工具链

## 目录
1. [简介](#简介)
2. [项目结构](#项目结构)
3. [核心组件](#核心组件)
4. [架构总览](#架构总览)
5. [详细组件分析](#详细组件分析)
6. [依赖关系分析](#依赖关系分析)
7. [性能考虑](#性能考虑)
8. [故障排除指南](#故障排除指南)
9. [结论](#结论)
10. [附录](#附录)

## 简介
本文件面向团队研发与运维，系统化说明本仓库的 CI/CD 流水线与部署实践。内容涵盖：
- GitHub Actions 单文件工作流配置，包含并行任务编排、环境变量注入与服务容器化（MySQL）。
- 后端 Maven 多模块项目的编译、质量门禁（Checkstyle）、单元测试与集成测试（ArchUnit/Failsafe）、覆盖率聚合（JaCoCo）。
- 前端 Node.js 环境、依赖安装、TypeScript 类型检查与 Vite 静态资源打包。
- 生产环境部署建议（服务器准备、配置文件管理、服务启动与监控），以及常见故障排查与性能优化建议。

## 项目结构
仓库采用前后端分离与后端多模块组织：
- 后端：Maven 聚合工程，包含 api、business、domain、framework、coverage 等子模块，统一在聚合根中声明插件与依赖版本。
- 前端：React + TypeScript + Vite，通过 package.json 定义脚本与依赖，vite.config.ts 配置开发与代理。
- CI：GitHub Actions 单文件 ci.yml 定义两个并行 job（后端质量门、前端检查与构建）。

```mermaid
graph TB
subgraph "CI"
GH["GitHub Actions<br/>触发: push/PR"]
end
subgraph "后端(Maven)"
POM["聚合根 pom.xml"]
API["api 模块"]
BUS["business 模块"]
DOM["domain 模块"]
FWK["framework 模块"]
COV["coverage 模块"]
TEST["backend-test / business-test"]
CHECK["Checkstyle 规则"]
JACOCO["JaCoCo 覆盖率"]
FSAFE["Failsafe 集成测试"]
end
subgraph "前端(Vite)"
PKG["package.json"]
VITE["vite.config.ts"]
HTML["index.html"]
end
GH --> |并行执行| BACK["后端质量门"]
GH --> |并行执行| FRONT["前端检查与构建"]
BACK --> POM
BACK --> API
BACK --> TEST
BACK --> CHECK
BACK --> JACOCO
BACK --> FSAFE
FRONT --> PKG
FRONT --> VITE
FRONT --> HTML
```

图表来源
- [ci.yml:1-81](file://.github/workflows/ci.yml#L1-L81)
- [pom.xml（聚合根）:1-130](file://backend/pom.xml#L1-L130)
- [api/pom.xml:1-29](file://backend/api/pom.xml#L1-L29)
- [checkstyle.xml:1-169](file://backend/config/checkstyle/checkstyle.xml#L1-L169)
- [package.json（前端脚本与依赖）:1-26](file://web/package.json#L1-L26)
- [vite.config.ts（Vite 构建配置）:1-18](file://web/vite.config.ts#L1-L18)
- [index.html（前端入口）:1-15](file://web/index.html#L1-L15)

章节来源
- [ci.yml:1-81](file://.github/workflows/ci.yml#L1-L81)
- [pom.xml（聚合根）:1-130](file://backend/pom.xml#L1-L130)
- [package.json（前端脚本与依赖）:1-26](file://web/package.json#L1-L26)
- [vite.config.ts（Vite 构建配置）:1-18](file://web/vite.config.ts#L1-L18)

## 核心组件
- GitHub Actions 工作流：定义触发分支、并行 job、运行环境与缓存策略。
- 后端质量门：Checkstyle 代码规范、ArchUnit 分层约束、JaCoCo 覆盖率聚合、Failsafe 集成测试。
- 前端质量与构建：TypeScript 类型检查、Vite 构建产物输出。
- 应用配置：Spring Boot application.yml 使用环境变量注入数据库连接信息；前端 Vite 开发代理指向后端。

章节来源
- [ci.yml:1-81](file://.github/workflows/ci.yml#L1-L81)
- [pom.xml（聚合根）:68-129](file://backend/pom.xml#L68-L129)
- [application.yml（后端应用配置）:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)
- [package.json（前端脚本与依赖）:1-26](file://web/package.json#L1-L26)
- [vite.config.ts（Vite 构建配置）:1-18](file://web/vite.config.ts#L1-L18)

## 架构总览
下图展示一次典型 CI 流程：push/PR 触发后，GitHub Actions 并行执行"后端质量门"和"前端检查与构建"。后端 job 启动 MySQL 服务容器，设置环境变量，执行 mvn verify 完成编译、测试、风格检查与覆盖率报告生成；前端 job 安装依赖、进行类型检查并构建静态资源。

```mermaid
sequenceDiagram
participant Dev as "开发者"
participant GH as "GitHub Actions"
participant BE as "后端 Job"
participant DB as "MySQL 服务容器"
participant FE as "前端 Job"
Dev->>GH : 推送/创建 PR
GH->>BE : 启动 ubuntu-latest + JDK17 + Maven 缓存
GH->>FE : 启动 ubuntu-latest + Node20
BE->>DB : 启动 mysql : 8.0 并健康检查
BE->>BE : 设置环境变量(DB_URL/用户名/密码)
BE->>BE : mvn -B clean verify
Note over BE,DB : Checkstyle/JaCoCo/Failsafe/ArchUnit 执行
FE->>FE : npm install
FE->>FE : npx tsc --noEmit
FE->>FE : npm run build
BE-->>GH : 上传 JaCoCo 报告制品
FE-->>GH : 产出构建产物
GH-->>Dev : 流水线结果(成功/失败)
```

图表来源
- [ci.yml:1-81](file://.github/workflows/ci.yml#L1-L81)
- [pom.xml（聚合根）:68-129](file://backend/pom.xml#L68-L129)
- [application.yml（后端应用配置）:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)
- [package.json（前端脚本与依赖）:1-26](file://web/package.json#L1-L26)

## 详细组件分析

### GitHub Actions 工作流（ci.yml）
- 触发条件：对 main/develop 分支 push、对 main 分支 pull_request。
- 并行任务：
  - backend-quality：Ubuntu 环境、JDK 17、Maven 缓存、MySQL 8.0 服务容器、环境变量注入、执行 mvn verify、上传 JaCoCo 报告。
  - frontend-check：Node 20、npm 安装依赖、tsc 类型检查、Vite 构建。
- 关键环境变量：DB_URL、DB_USERNAME、DB_PASSWORD 用于后端数据源配置。

**更新** 移除了对已删除的 Actions工作流配置.md 文件的引用，当前所有CI/CD配置集中在单一的 ci.yml 文件中。

章节来源
- [ci.yml:1-81](file://.github/workflows/ci.yml#L1-L81)

### 后端 Maven 多模块构建与质量门禁
- 聚合根 pom.xml：
  - 声明 Spring Boot 父工程与 Java 17。
  - 定义模块列表：api、business、framework、domain、business-test、backend-test、coverage。
  - dependencyManagement 统一管理内部模块与第三方依赖版本。
  - 构建插件：
    - maven-failsafe-plugin：执行 **IT.java** 集成测试。
    - maven-checkstyle-plugin：绑定 verify 阶段，强制风格与复杂度规则。
    - jacoco-maven-plugin：prepare-agent 采集覆盖率，report 生成报告；覆盖率硬门禁集中在 coverage 聚合模块。
- api 模块：
  - spring-boot-maven-plugin 指定主类，便于打包可执行 JAR。
- 应用配置 application.yml：
  - server.port 默认 8080，可通过 SERVER_PORT 覆盖。
  - 数据源 URL/用户名/密码通过环境变量注入，默认指向本地 scaffold_db。
- 集成测试配置 application.yml（business-test）：
  - 与主应用一致的数据源与环境变量占位符，确保测试环境一致性。

```mermaid
flowchart TD
Start(["mvn -B clean verify"]) --> Compile["编译所有模块"]
Compile --> Test["执行单元测试与 ArchUnit"]
Test --> IT["Failsafe 执行集成测试(IT)"]
IT --> Style["Checkstyle 代码风格与复杂度校验"]
Style --> Coverage["JaCoCo 覆盖率采集与报告生成"]
Coverage --> End(["构建结束"])
```

图表来源
- [pom.xml（聚合根）:68-129](file://backend/pom.xml#L68-L129)
- [api/pom.xml:18-28](file://backend/api/pom.xml#L18-L28)
- [application.yml（后端应用配置）:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)
- [application.yml（集成测试配置）:1-12](file://backend/business-test/src/test/resources/application.yml#L1-L12)

章节来源
- [pom.xml（聚合根）:1-130](file://backend/pom.xml#L1-L130)
- [api/pom.xml:1-29](file://backend/api/pom.xml#L1-L29)
- [application.yml（后端应用配置）:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)
- [application.yml（集成测试配置）:1-12](file://backend/business-test/src/test/resources/application.yml#L1-L12)

### 前端构建流程（Vite + TypeScript）
- package.json：
  - scripts：dev、build（先 tsc 再 vite build）、preview。
  - dependencies：react、react-dom、react-router-dom、antd、axios 等。
  - devDependencies：typescript、vite、@vitejs/plugin-react 等。
- vite.config.ts：
  - React 插件启用。
  - 开发服务器端口 3000，/api 请求代理到 http://localhost:8080。
- index.html：
  - 入口挂载点 #root，加载 src/app/main.tsx。

```mermaid
flowchart TD
NPM["npm install"] --> TSC["npx tsc --noEmit"]
TSC --> BUILD["npm run build (tsc && vite build)"]
BUILD --> OUTPUT["生成静态资源(dist)"]
```

图表来源
- [package.json（前端脚本与依赖）:1-26](file://web/package.json#L1-L26)
- [vite.config.ts（Vite 构建配置）:1-18](file://web/vite.config.ts#L1-L18)
- [index.html（前端入口）:1-15](file://web/index.html#L1-L15)

章节来源
- [package.json（前端脚本与依赖）:1-26](file://web/package.json#L1-L26)
- [vite.config.ts（Vite 构建配置）:1-18](file://web/vite.config.ts#L1-L18)
- [index.html（前端入口）:1-15](file://web/index.html#L1-L15)

### Docker 容器化与编排（建议）
当前仓库未提供 Dockerfile 与 docker-compose 文件，但可按以下最佳实践补充：
- 后端镜像：基于 OpenJDK 17 或 Eclipse Temurin，将 Spring Boot 可执行 JAR 作为镜像入口。
- 前端镜像：基于 nginx 或 node 静态服务，将 vite 构建产物 dist 目录拷贝至镜像。
- 编排：docker-compose 同时启动后端、前端与 MySQL，并通过环境变量注入数据库连接信息。
- 环境变量管理：使用 .env 文件或密钥管理服务，避免在镜像或配置中硬编码敏感信息。

[本节为概念性指导，不直接分析具体文件]

### 生产环境部署指南（建议）
- 服务器准备：
  - 安装 JDK 17（后端运行时）、Node.js（如需在前端构建阶段使用）、Nginx（静态资源托管）。
  - 安装并初始化 MySQL 8.0，创建数据库与用户，导入必要 SQL。
- 配置文件管理：
  - 使用环境变量或外部配置文件覆盖 application.yml 中的敏感项（如 DB_URL、DB_USERNAME、DB_PASSWORD、SERVER_PORT）。
  - 前端静态资源由 Nginx 托管，反向代理 /api 到后端服务。
- 服务启动与监控：
  - 后端以 systemd 或容器方式运行，暴露端口（默认 8080）。
  - 前端通过 Nginx 监听 80/443，转发静态资源与 API 请求。
  - 接入日志收集与指标监控（如 ELK、Prometheus/Grafana），关注 JVM 内存、GC、慢查询与接口耗时。

[本节为概念性指导，不直接分析具体文件]

## 依赖关系分析
- 后端模块依赖方向：
  - api 依赖 framework、business。
  - business 依赖 domain、framework。
  - domain 与 framework 为底层基础模块。
- CI 依赖：
  - 后端 job 依赖 MySQL 服务容器与 Maven 缓存。
  - 前端 job 依赖 Node 20 与 npm 缓存。

```mermaid
graph LR
API["scaffold-api"] --> FWK["scaffold-framework"]
API --> BUS["scaffold-business"]
BUS --> DOM["scaffold-domain"]
BUS --> FWK
DOM --> FWK
```

图表来源
- [api/pom.xml:13-17](file://backend/api/pom.xml#L13-L17)
- [pom.xml（聚合根）:44-67](file://backend/pom.xml#L44-L67)

章节来源
- [api/pom.xml:1-29](file://backend/api/pom.xml#L1-L29)
- [pom.xml（聚合根）:1-130](file://backend/pom.xml#L1-L130)

## 性能考虑
- 后端构建与测试：
  - 利用 Maven 缓存加速依赖下载与构建。
  - 合理划分模块，减少不必要的编译范围。
  - 控制集成测试数量与数据量，避免 CI 时间过长。
- 前端构建：
  - 使用 npm 缓存与 pnpm/yarn 替代方案提升安装速度。
  - 按需拆分路由与组件，减小包体积。
- 运行时性能：
  - 后端开启连接池、SQL 慢查询日志、JVM GC 调优。
  - 前端启用 Gzip/Brotli 压缩与 CDN 缓存。

[本节为通用建议，不直接分析具体文件]

## 故障排除指南
- CI 失败常见原因：
  - Checkstyle 违规：查看控制台输出定位问题文件与规则，按提示修复。
  - 集成测试失败：确认 MySQL 服务容器已就绪、环境变量正确、数据库表结构与数据存在。
  - 前端类型检查失败：根据 tsc 报错修正类型定义或依赖缺失。
- 本地调试建议：
  - 后端：使用 application.yml 的环境变量占位符，确保本地 MySQL 连通。
  - 前端：确认 vite 代理目标地址与后端端口一致。
- 覆盖率门禁：
  - 若覆盖率不足，优先补充关键路径测试用例，必要时调整 excludes 策略。

**更新** 移除了对已删除的 Plus集成.md 文件的引用，故障排除指南聚焦于当前实际使用的工具链（GitHub Actions、Maven、Vite等）。

章节来源
- [ci.yml:1-81](file://.github/workflows/ci.yml#L1-L81)
- [pom.xml（聚合根）:68-129](file://backend/pom.xml#L68-L129)
- [application.yml（后端应用配置）:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)
- [package.json（前端脚本与依赖）:1-26](file://web/package.json#L1-L26)

## 结论
本项目通过 GitHub Actions 实现了前后端并行自动化流水线，结合 Maven 多模块与质量工具（Checkstyle、ArchUnit、JaCoCo、Failsafe）形成完整的 L2 机器强制层。前端以 Vite + TypeScript 保证类型安全与快速构建。建议在现有基础上补充 Docker 化与生产部署配置，完善监控与告警，进一步提升交付效率与稳定性。

**更新** 当前CI/CD配置更加简洁，所有工作流逻辑集中在单一 ci.yml 文件中，便于维护和管理。

[本节为总结性内容，不直接分析具体文件]

## 附录
- Harness Engineering 理念与两层约束体系（L1/L2）在本项目中落地体现：
  - L1：规则与 Skill 指导 AI 行为。
  - L2：Checkstyle、ArchUnit、JaCoCo、CI 门禁保障质量。
- 建议扩展：
  - 前端引入 ESLint 与边界规则，增强 L2 能力。
  - 引入 Flyway 管理数据库迁移。
  - 引入 git-secrets/trivy 扫描敏感信息与漏洞。

章节来源
- [Harness-Engineering-开发指南.md:1-612](file://Harness-Engineering-开发指南.md#L1-L612)