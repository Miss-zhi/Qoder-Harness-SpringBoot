<!--
  Copyright (c) 2020-06-29 Qoder. All rights reserved.
-->

# Scaffold 全栈工程模板

> 仓库 `qoder-harness-scaffold` · 基于 Qoder + Harness 驾驭工程的 Spring Boot + React 全栈脚手架（内部工程名 Scaffold，克隆后目录名可自定义）。

## 项目定位

**Scaffold** 是一套开箱即用的**全栈工程脚手架模板**，由增强版 `scaffold-agent` 一键生成。它在 [Harness 组件化演示工程](https://gitee.com/Y56223547/harness) 的工程范式之上，额外补齐了一层**机器强制质量门（L2）**，让「Harness Engineering（驾驭工程）」思想不仅停留在 AI 规则约束（L1），更落到 `mvn verify` / CI 阶段的自动化硬拦截。

> 与 Harness 演示工程不同，本模板**不携带任何业务模块**（如 memory / user / skill），只保留一个干净、可编译、可验证的骨架，供你从零起步搭建新项目。

## 什么是 Harness Engineering

**Harness Engineering（驾驭工程）** 不是「把需求丢给 AI 让它自由发挥」，而是通过工程手段为 Agent 搭建一套**约束框架（Harness）**——围绕「**构建上下文 → 约束 → 工具 → 自动化校验 → 反馈回路**」五个支柱，让 Agent 在真实工程项目中**稳定地完成开发、测试、Review 和迭代任务**，而不是产出一次性的、不可维护的「演示代码」。

本模板把这五个支柱全部固化为**开箱即用、可运行**的工程资产：

| 支柱 | 解决大模型的什么问题 | 本模板中的落地 |
|------|-------------------|---------------|
| **① 构建上下文** | 不了解项目全貌，容易越界、重复造轮子 | `.qoder/AGENTS.md` 声明架构/依赖/边界 · `repowiki/` 知识库 · 需求文档先行（`create-proposal`） |
| **② 约束** | 有自己的编码偏好，输出不合团队规范 | `.qoder/rules/` 22 条编码规范（分层依赖、命名、异常、安全…）覆盖 AI 偏好 |
| **③ 工具** | 手写全套模板代码，易错且不一致 | `.qoder/skills/` 13 个 Skill + `agents/` 6 个 SubAgent，模板驱动生成 建表→Domain→Service→API→前端 全链路 |
| **④ 自动化校验** | 声称「写好了」，却无人验证对错 | L2 机器强制层：ArchUnit（分层+质量）+ Checkstyle（风格）+ JaCoCo（覆盖率）+ 三层测试体系，`mvn verify` 一键判定 |
| **⑤ 反馈回路** | 错误发现太晚，在错误方向上越走越远 | GitHub Actions CI 每次推送自动跑质量门 · CodeReview Agent 独立审查 · 构建/测试失败即时回传给 Agent 修正 |

```
         ┌───────────── 反馈回路（CI / CodeReview / 测试结果）─────────────┐
         │                                                              ↓
  ① 构建上下文  →  ② 约束  →  ③ 工具生成  →  ④ 自动化校验  →  开发/测试/Review/迭代
  (AGENTS/wiki)    (rules)    (skills/agents)   (ArchUnit/CI)          ↑
         └──────────────────────── 校验不通过则打回重来 ────────────────┘
```

> 一句话：**Harness = 给 Agent 套上「上下文 + 约束 + 工具 + 校验 + 反馈」五重缰绳，把「AI 能写代码」升级为「AI 能在真实工程里持续、可靠地交付」。**

> **两个视角如何统一**：上面的**五支柱**是「能力视角」（Harness 要做哪五件事）；下文的 **L1 / L2** 是「强制力视角」（约束是软是硬）。两者的对应关系：支柱 ①②③ 主要由 **L1 AI 规则层**（.qoder/ 的 rules/skills/agents）以 Prompt 级软约束实现；支柱 ④ 由 **L2 机器强制层**（ArchUnit/Checkstyle/JaCoCo）以工具级硬约束实现；支柱 ⑤ 则跨 L1（CodeReview Agent）与 L2（CI 自动跑质量门）共同构成闭环。简而言之：**五支柱回答“驾驭什么”，L1/L2 回答“靠什么强制”**。

## 血缘：站在 Harness 之上

本模板的工程基因来自 **Harness**：[https://gitee.com/Y56223547/harness](https://gitee.com/Y56223547/harness)。

Harness 已经建立了完善的 **L1 AI 规则层**——通过 `.qoder/` 下的 rules / agents / skills / commands，从上述五支柱的「构建上下文 / 约束 / 工具」三个维度驾驭 AI。但 L1 是 **Prompt 级软约束**：一旦 AI 不遵守，无人拦截。

Scaffold 在此基础上补齐了支柱 ④——**机器强制质量层（L2）**，把「靠自觉」变成「靠工具强制」，并依托 CI 把支柱 ⑤ 的反馈回路自动化。

### 在 harness-master 基础上新增了什么

| # | 新增能力 | 落地位置 | 作用 |
|---|---------|---------|------|
| 1 | **ArchUnit 分层依赖测试** | `backend-test/.../architecture/LayerDependencyTest.java` | 用测试固化单向依赖链，越界依赖即构建失败 |
| 2 | **ArchUnit 代码质量测试** | `backend-test/.../architecture/CodeQualityTest.java` | 禁止硬编码密钥、禁止吞异常等，违规即失败 |
| 3 | **Checkstyle 风格门** | `backend/config/checkstyle/checkstyle.xml` | 强制文件 ≤300 行 / 方法 ≤50 行 / 参数 ≤5 个 / 嵌套 ≤3 层 |
| 4 | **JaCoCo 覆盖率报告** | 各模块 `pom.xml` 插件配置 | `mvn verify` 自动产出覆盖率报告 |
| 5 | **GitHub Actions CI** | `.github/workflows/ci.yml` | 后端 `mvn -B clean verify` + 前端 `tsc --noEmit` + `build` 双门禁 |
| 6 | **一键编排脚手架** | `.qoder/agents/scaffold-agent/run.ps1` | 相比 harness 手工替换令牌，改为 `run.ps1` 一键物化 6 步生成 |
| 7 | **单一数据源参数化** | `scaffold-agent/vars.ps1`【①项目参数】 | 项目名/包名/端口集中在一处，`packagePath` 等派生变量自动推导 |
| 8 | **无 BOM 写文件工具** | `scaffold-agent/vars.ps1` `Write-Utf8` | 规避 PowerShell 5.1 写入 BOM 导致 `javac` 报 `\ufeff` |
| 9 | **版本集中管理** | 父 `pom.xml` `<properties>` | 质量工具（ArchUnit/Checkstyle/JaCoCo）版本统一管理 |

> 一句话概括：**Harness 给了 AI「该怎么写」的规则，Scaffold 再加上「写错了会被机器拦下」的门。**

## 两层约束体系

```
┌─────────────────────────────────────────────────────────┐
│  L1  AI 规则层（软约束 · Prompt 级 · 来自 Harness）       │
│  .qoder/  rules 22 · agents 6 · skills 13 · commands 7   │
│  → 指导 AI 输出符合规范，但不遵守时无人拦截               │
├─────────────────────────────────────────────────────────┤
│  L2  机器强制层（硬约束 · 工具级 · Scaffold 新增）        │
│  ArchUnit · Checkstyle · JaCoCo · GitHub Actions CI      │
│  → mvn verify / CI 阶段自动拦截，违规即构建失败           │
└─────────────────────────────────────────────────────────┘
```

| 层 | 形态 | 载体 | 违规后果 |
|----|------|------|---------|
| L1 AI 规则层 | 软约束 | `.qoder/rules/*.mdc` 等 | 依赖 AI 自觉，可能被绕过 |
| L2 机器强制层 | 硬约束 | ArchUnit / Checkstyle / JaCoCo / CI | `mvn verify` 直接失败，无法提交 |

## 技术栈

| 层 | 技术 | 版本 |
|----|------|------|
| 后端框架 | Java + Spring Boot | 17 / 3.2.0 |
| ORM | MyBatis（mybatis-spring-boot-starter） | 3.0.3 |
| 数据库 | MySQL | 8.0 |
| 前端框架 | React + TypeScript | 18 / 5.3 |
| UI 组件库 | Ant Design | 5.12 |
| 后端构建 | Maven | - |
| 前端构建 | Vite | 5.0 |
| 质量门 | ArchUnit + Checkstyle + JaCoCo | - |

## 核心架构

### 后端：Maven 多模块

严格遵守单向依赖链，由 ArchUnit 测试强制校验：

```
api (Controller) ──→ business (Service) ──→ domain (Entity + Mapper)
                                                  ↑
                                        framework (基础工具，零外部依赖)
```

| 模块 | 职责 | 依赖 |
|------|------|------|
| `api` | Controller、Form、启动入口 | business |
| `business` | Service 业务编排 | domain |
| `domain` | Entity、Mapper、DO、分页对象 | framework |
| `framework` | 统一响应、元组工具类 | 无外部依赖 |
| `business-test` | Service 层集成测试 | Spring Boot Test + setup/verify.sql |
| `backend-test` | API 层集成测试 + **架构/质量测试（L2）** | MockMvc + ArchUnit |
| `component-test` | 组件层单元测试 | JUnit + Mockito |

### 前端：React 四层架构

```
ui/pages（页面组件）→ service（API 调用层）→ infra/http（HTTP 客户端）→ 后端 API
     ↑
app（路由 + 布局）
```

## 快速开始

### 前置条件

- JDK 17+
- Maven 3.8+
- Node.js 18+
- MySQL 8.0

### 1. 初始化数据库

```bash
mysql -u root -p -e "CREATE DATABASE IF NOT EXISTS scaffold_db DEFAULT CHARACTER SET utf8mb4;"
```

### 2. 构建并验证后端（含 L2 质量门）

```bash
cd backend
mvn -B clean verify
```

> 使用 `verify` 而非 `install -DskipTests`：`verify` 会触发 ArchUnit 分层/质量测试 + Checkstyle 风格门 + JaCoCo 报告。预期结果 `Tests run: 10, Failures: 0, BUILD SUCCESS`。

### 3. 启动后端

```bash
# 从 backend 根目录启动，-am 会连带构建 api 依赖的 business/domain/framework
cd backend
mvn -pl api -am spring-boot:run
```

> 上一步的 `mvn verify` 只构建、不会把各模块安装到本地仓库，因此单独 `cd api; mvn spring-boot:run` 会找不到依赖。用 `-pl api -am` 从 reactor 连带构建依赖即可；或先执行 `mvn install -DskipTests` 再 `cd api; mvn spring-boot:run`。

后端默认启动在 `http://localhost:8080`

### 4. 启动前端

```bash
cd web
npm install
npm run dev
```

前端默认启动在 `http://localhost:3000`，自动代理 `/api` 请求到后端。

## 项目结构

```
qoder-harness-scaffold/            # 克隆后的仓库根目录（本地目录可自定义）
├── backend/                     # Spring Boot 多模块后端
│   ├── pom.xml                  # 父 POM 聚合 + 质量插件版本管理
│   ├── api/                     # Controller + 启动入口
│   ├── business/                # Service 业务编排
│   ├── domain/                  # Entity + Mapper + 分页
│   ├── framework/               # 基础工具模块
│   ├── business-test/           # Service 集成测试
│   ├── component-test/          # 组件单元测试
│   ├── backend-test/            # API 集成测试 + 架构/质量测试（L2）
│   └── config/checkstyle/       # Checkstyle 风格门配置（L2）
│
├── web/                         # React 前端（app / ui / service / infra）
│
├── Documents/                   # 全生命周期文档
│   ├── Sql变更/                 # 数据库迁移脚本
│   ├── 需求分析/                # 需求与方案文档
│   └── 测试报告/                # 测试执行报告
│
├── .qoder/                      # Qoder AI 工程化配置（L1）
│   ├── agents/                  # 自定义 SubAgent（含增强版 scaffold-agent）
│   ├── commands/                # 快捷命令
│   ├── rules/                   # 22 条编码规范约束
│   └── skills/                  # 13 个 AI Skill 包
│
├── .github/workflows/ci.yml     # GitHub Actions CI（L2）
├── .gitignore
├── Harness-Engineering-新人开发指南.md
└── README.md
```

## 相关资源

- **Harness 组件化演示工程（工程基因来源）**：[https://gitee.com/Y56223547/harness](https://gitee.com/Y56223547/harness)
- **新人开发指南**：[`Harness-Engineering-新人开发指南.md`](./Harness-Engineering-新人开发指南.md)，含 Phase 0~7 全流程与两层约束体系详解
- **脚手架智能体使用说明**：[`.qoder/agents/scaffold-agent/20260721-102604-脚手架智能体使用说明.md`](./.qoder/agents/scaffold-agent/20260721-102604-脚手架智能体使用说明.md)，含 `scaffold-agent` 参数、物化机制与在 harness-master 基线上的增量
- **Qoder 从入门到精通**：[https://qoder.jibao168.com/](https://qoder.jibao168.com/)
- **Agent 从入门到精通**：[https://agent.jibao168.com/](https://agent.jibao168.com/)

## 许可证

Copyright (c) 2020-06-29 Qoder. All rights reserved.
