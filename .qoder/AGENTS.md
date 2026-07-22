# 脚手架模板（Harness Engineering 全栈工程模板）

## 项目背景

本工程是一个**可复用的全栈脚手架模板**，用于快速搭建基于 Maven 多模块聚合（后端）与 React 四层架构（前端）的中后台项目。它不承载具体业务，而是提供一套开箱即用的工程骨架、分层约束与标准化 CRUD 开发范式，作为新项目的起点。

模板遵循 **Harness Engineering** 方法论，通过两层机制保障工程一致性与质量：

- **L1 AI 编排层**（`.qoder/`）：以 `rules`（编码规范）、`skills`（生成/校验能力）、`commands`（标准操作）、`agents`（子代理）驱动 AI 按规范生成代码。
- **L2 机器强制层**：由 ArchUnit（分层依赖 + 代码质量）、Checkstyle（复杂度红线）、JaCoCo（覆盖率）及 GitHub Actions CI 在 `mvn verify` 时强制校验，违反即构建失败。

当前前端仅内置一个仪表盘示例页（`DashboardPage`，含 mock 数据），后端不含任何业务实体，开发者可基于 `create-domain`/`create-service`/`create-api`/`create-web-page` 等技能快速扩展业务模块。

## 技术框架

| 层 | 技术 | 版本 |
|----|------|------|
| 后端框架 | Java + Spring Boot | 17 / 3.2.0 |
| ORM | MyBatis（mybatis-spring-boot-starter） | 3.0.3 |
| 数据库 | MySQL（scaffold_db） | 8.0 |
| 前端框架 | React + TypeScript | 18.2 / 5.3 |
| UI 组件库 | Ant Design | 5.12 |
| 构建工具 | Maven（后端）/ Vite（前端） | - / 5.0 |
| HTTP 客户端 | Axios | 1.6 |
| 路由 | React Router DOM | 6.20 |
| 质量门 | ArchUnit / Checkstyle / JaCoCo | 1.3.0 / 10.12.4 / 0.8.11 |

## 项目结构

```
Template/
├── backend/                   # Spring Boot 多模块后端聚合（groupId: com.scaffold）
│   ├── pom.xml                # 聚合父 POM（scaffold-backend，声明 6 个子模块）
│   ├── api/                   # Controller + Form + ScaffoldApplication 启动入口
│   ├── business/              # Service 业务编排
│   ├── domain/                # BaseEntity + 分页对象 + Mapper
│   ├── framework/             # 基础工具模块（Result / Tuple2，零外部依赖）
│   ├── business-test/         # Service 层集成测试（IT）
│   ├── backend-test/          # API 层集成测试（IT）+ 架构合规测试（ArchUnit）
│   ├── component-test/        # 组件层单元测试目录（未纳入聚合 modules）
│   └── config/checkstyle/     # 共享 Checkstyle 规则
│
├── web/                       # React 前端（package name: scaffold-web）
│   ├── package.json
│   ├── vite.config.ts
│   ├── tsconfig.json
│   ├── index.html
│   └── src/                   # app / infra / service / ui 四层
│
├── Documents/                 # 项目文档
│   ├── Sql变更/
│   ├── 需求分析/
│   └── 测试报告/
│
├── .qoder/                    # Qoder AI 编排配置（L1 规范层）
│   ├── agents/
│   ├── commands/
│   ├── rules/
│   ├── skills/
│   ├── repowiki/
│   └── AGENTS.md
│
├── .github/workflows/ci.yml   # CI 质量门（后端 verify + 前端 tsc/build）
├── .scaffold/                 # 脚手架生成脚本（step1~step6）
├── .gitignore
├── README.md
└── Harness-Engineering-新人开发指南.md
```

## 后端分层架构

采用 Maven 多模块聚合，严格遵守单向依赖链（由 `backend-test` 的 ArchUnit 分层测试强制校验）：

```
api (Controller) ──→ business (Service) ──→ domain (Entity + Mapper)
                                                  ↓
                                          framework (基础工具类)
```

`api` 除依赖 `business` 外，也直接依赖 `framework`；`domain` 依赖 `framework` 与 MyBatis。测试模块 `business-test` 依赖 `business`，`backend-test` 依赖 `api`。

### 依赖规则

| 层 | 模块 | 职责 | 允许依赖 |
|----|------|------|---------|
| api | scaffold-api | Controller / Form / 启动入口 | business + framework + spring-boot-starter-web |
| business | scaffold-business | Service 业务编排 | domain + framework |
| domain | scaffold-domain | Entity / Mapper / DO | framework + MyBatis |
| framework | scaffold-framework | 基础工具类（Result、Tuple2） | 无外部依赖 |
| business-test | scaffold-business-test | Service 层集成测试 | business + spring-boot-starter-test |
| backend-test | scaffold-backend-test | API 层集成测试 + 架构合规测试 | api + spring-boot-starter-test |

## 质量保障（L2 机器强制层）

在 `backend/` 目录执行 `mvn clean verify` 触发完整质量门：

- **ArchUnit**：校验单向依赖链、包结构，以及禁止硬编码密钥等代码质量红线（`LayerDependencyTest` / `CodeQualityTest`）。
- **Checkstyle**：强制文件 ≤300 行、方法 ≤50 行、参数 ≤5 个、嵌套 ≤3 层。
- **JaCoCo**：生成覆盖率报告。
- **GitHub Actions**：`.github/workflows/ci.yml` 在 push/PR 时自动执行后端 `mvn clean verify` 与前端 `tsc --noEmit` + `npm run build`。

## AI 编排资产（L1 规范层）

`.qoder/` 目录提供随项目一同分发的 AI 能力：

- **rules/**：分层编码规范（Domain/Service/API/Web 各层、异常、日志、复杂度、安全等），随对话自动生效。
- **skills/**：可调用的生成与校验能力，如 `create-table`、`create-domain`、`create-service`、`create-api`、`create-web-page` 及对应的集成测试生成技能。
- **commands/**：标准操作指令，如 `start-server`、`start-web`、`start-all` 与 git 提交/合并流程。
- **agents/**：面向完整流程的子代理（如全栈 CRUD 模块生成、构建部署、集成测试编排）。
