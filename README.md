# Harness Engineering Scaffold

> Harness Engineering（驾驭工程）方法论的完整落地模板。通过四大支柱——项目手册、知识体系、机器强制质量门、Skill 体系——约束 AI 编码行为，让 LLM 产出的代码开箱即通过工程质量门。一键生成 Spring Boot + React 全栈工程。

## 项目定位

**本仓库是模板源，不是可直接运行的项目。** 它包含工程骨架、质量门配置、AI 规则/技能资产，以及负责物化这一切的 `scaffold-agent` 生成器。

正确使用方式：用 `scaffold-agent` 输入你的项目参数（名称、包名、数据库…）→ 生成一个全新的、属于你的工程 → **生成后本模板即完成使命**。

模板在 [Harness 组件化演示工程](https://gitee.com/Y56223547/harness) 的工程范式之上，补齐了**机器强制质量层（L2）**——让「驾驭工程」不仅停留在 AI 规则约束（L1），更落到 `mvn verify` / CI 阶段的硬拦截。

## 如何使用

### 前置条件

**后端（固定）**：JDK 17+ · Maven 3.8+ · MySQL 8.0

**前端（可替换）**：默认 React + Vite，但前端技术栈可按需替换为 Vue、Angular 等，只需修改 `web/` 目录和对应的 Skill/Rule 即可。

**AI 工具**：推荐 [Qoder IDE](https://qoder.jibao168.com/)（`repowiki` 本地知识库为其独有能力）；其他 AI 智能体软件也可实现规则/Skill/Agent 约束，按各自格式迁移 `.qoder/` 资产即可。

### 生成新项目

在 Qoder 对话框中输入：
```
/scaffold-agent
```

Agent 会询问以下参数后自动生成完整工程：

| 参数 | 示例 |
|------|------|
| 输出目录 | `D:\DEV\CODE\Crm` |
| 项目名（PascalCase） | `Crm` |
| 显示名 | `CRM 客户管理` |
| 包名 | `com.crm` |
| 数据库名 | `crm_db` |
| 后端端口 | `8080` |
| 前端端口 | `3000` |

### 验证生成结果

```bash
# 后端：一条命令跑完全部质量门
cd {你的项目}/backend
mvn -B clean verify
# 预期：BUILD SUCCESS

# 前端：启动开发服务
cd {你的项目}/web
npm install && npm run dev
```

> 生成后的新项目才是你日常开发的工作目录，本模板仓库无需再操作。

## 核心架构

### 后端：Maven 多模块（组件化模块化单体）

单体部署，内部按业务领域拆成可独立编译的组件，ArchUnit 强制单向依赖链：

```
api (Controller) ──→ business (BizService 编排) ──→ component-{name} (业务组件)
                            │                              │
                            └──────────────┬───────────────┘
                                            ↓
                                   domain (Entity + Mapper)
                                            ↑
                                 framework (基础工具，零外部依赖)
```

| 模块 | 职责 |
|------|------|
| `api` | Controller、Form、启动入口 |
| `business` | BizService 薄编排层（组合组件/领域） |
| `component-{name}` | 业务组件（interfaces + implementations）·按需创建 |
| `domain` | Entity、Mapper、DO、分页对象 |
| `framework` | 统一响应、元组工具类（零外部依赖） |
| `business-test` | BizService 集成测试（Spring Boot Test + setup/verify.sql） |
| `backend-test` | API 集成测试 + 架构/质量测试（ArchUnit） |
| `component-test` | 业务组件单元测试（JUnit + Mockito，按需纳入 modules） |
| `coverage` | JaCoCo 跨模块覆盖率聚合 + 85% 硬门禁 |

### 前端：React 四层架构

```
ui/pages（页面组件）→ service（API 调用层）→ infra/http（HTTP 客户端）→ 后端 API
     ↑
app（路由 + 布局）
```

## 两层约束体系

```
┌─────────────────────────────────────────────────────────┐
│  L1  AI 规则层（软约束 · Prompt 级）                       │
│  .qoder/  rules 22 · agents 6 · skills 13 · commands 7   │
│  → 指导 AI 输出符合规范，但不遵守时无人拦截               │
├─────────────────────────────────────────────────────────┤
│  L2  机器强制层（硬约束 · 工具级 · Scaffold 新增）        │
│  ArchUnit · Checkstyle · JaCoCo · GitHub Actions CI      │
│  → mvn verify / CI 阶段自动拦截，违规即构建失败           │
└─────────────────────────────────────────────────────────┘
```

**L1** 让 AI"尽量写对"，**L2** 保证"写错了也进不去"。

### L2 具体门禁

| 工具 | 位置 | 强制内容 |
|------|------|---------|
| ArchUnit | `backend-test/architecture/` | 分层单向依赖（5 条）+ 代码质量（5 条） |
| Checkstyle | `backend/config/checkstyle/` | 文件≤300行 / 方法≤50行 / 参数≤5 / 嵌套≤3 / 圈复杂度≤10 / 命名规范 |
| JaCoCo | `backend/coverage/pom.xml` | 跨模块合并 + 行覆盖率≥85%（排除样板代码） |
| GitHub Actions | `.github/workflows/ci.yml` | push/PR 自动跑后端 `mvn verify` + 前端 `tsc` + `build` |

### Harness Engineering 五支柱

| 支柱 | 解决什么问题 | 落地方式 |
|------|------------|---------|
| ① 构建上下文 | AI 不了解项目全貌 | `AGENTS.md` + `repowiki/` + 需求文档先行 |
| ② 约束 | AI 有自己的编码偏好 | 22 条 rules 覆盖分层/命名/异常/安全 |
| ③ 工具 | 手写模板易错且不一致 | 13 Skill + 6 Agent 驱动全链路生成 |
| ④ 自动化校验 | 无人验证对错 | ArchUnit + Checkstyle + JaCoCo + 三层测试 |
| ⑤ 反馈回路 | 错误发现太晚 | CI 自动质量门 + CodeReview Agent |

```
  ① 上下文  →  ② 约束  →  ③ 工具生成  →  ④ 自动化校验  →  ⑤ 反馈回路
  (AGENTS)      (rules)    (skills)        (L2 工具)       (CI / CR)
                                                              │
                         ←── 校验不通过则打回重来 ─────────────┘
```

## 技术栈

| 层 | 技术 | 版本 |
|----|------|------|
| 后端 | Java + Spring Boot | 17 / 3.2.0 |
| ORM | MyBatis | 3.0.3 |
| 数据库 | MySQL | 8.0 |
| 前端 | React + TypeScript + Ant Design | 18 / 5.3 / 5.12 |
| 构建 | Maven（后端）/ Vite（前端） | - / 5.0 |
| 质量门 | ArchUnit / Checkstyle / JaCoCo | 1.3.0 / 10.12.4 / 0.8.11 |

## 项目结构

```
scaffold/
├── backend/                     # Spring Boot 多模块后端
│   ├── pom.xml                  # 父 POM（聚合 + 质量插件版本管理）
│   ├── api/                     # Controller + 启动入口
│   ├── business/                # BizService 编排
│   ├── component-{name}/        # 业务组件（按需创建）
│   ├── domain/                  # Entity + Mapper
│   ├── framework/               # 基础工具
│   ├── business-test/           # Service 层集成测试
│   ├── backend-test/            # API 集成测试 + ArchUnit（L2）
│   ├── component-test/          # 组件单元测试（按需）
│   ├── coverage/                # JaCoCo 覆盖率聚合（L2）
│   └── config/checkstyle/       # Checkstyle 配置（L2）
│
├── web/                         # React 前端（app / ui / service / infra）
├── Documents/                   # Sql变更 / 需求分析 / 测试报告
├── .qoder/                      # AI 工程化配置（L1）
├── .github/workflows/ci.yml     # CI 质量门（L2）
└── README.md
```

## 相关资源

- **开发指南**：[`Harness-Engineering-开发指南.md`](./Harness-Engineering-开发指南.md) — Phase 0~7 全流程 + 架构决策指南
- **脚手架智能体**：[`.qoder/agents/scaffold-agent/`](./.qoder/agents/scaffold-agent/脚手架智能体使用说明.md) — 一键生成新工程
- **Harness 演示工程**：[https://gitee.com/Y56223547/harness](https://gitee.com/Y56223547/harness)
- **Qoder 文档**：[https://qoder.jibao168.com/](https://qoder.jibao168.com/) · [Agent 文档](https://agent.jibao168.com/)


