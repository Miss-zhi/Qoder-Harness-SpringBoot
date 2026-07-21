# Harness 课程演示工程

## 项目背景

Harness 是一个全栈组件化演示工程，用于演示在大型工程中如何通过 Maven 多模块聚合与 React 四层架构，实现前后端解耦开发、依赖隔离及标准化 CRUD 快速开发。

项目以"记忆管理"（Memory）和"用户管理"（User）为核心业务载体，贯穿从数据库建表、后端组件化编排、前端四层架构到统一启动的完整生命周期。核心展示 **组件化工程思想**——将独立业务能力封装为可插拔组件，通过接口/实现分离实现业务逻辑与基础设施的解耦。

## 技术框架

| 层 | 技术 | 版本 |
|----|------|------|
| 后端框架 | Java + Spring Boot | 17 / 3.2.0 |
| ORM | MyBatis（mybatis-spring-boot-starter） | 3.0.3 |
| 数据库 | MySQL | 8.0 |
| 前端框架 | React + TypeScript | 18 / 5.3 |
| UI 组件库 | Ant Design | 5.12 |
| 构建工具 | Maven（后端）/ Vite（前端） | - / 5.0 |
| HTTP 客户端 | Axios | 1.6 |
| 路由 | React Router DOM | 6.20 |

## 项目结构

```
Harness/
├── backend/                   # Spring Boot 多模块后端聚合
│   ├── pom.xml                # 父 POM
│   ├── api/                   # Controller + 启动入口
│   ├── business/              # BizService 业务编排
│   ├── domain/                # Entity + Mapper
│   ├── framework/             # 基础工具模块（零外部依赖）
│   ├── component-memory/      # 记忆管理组件（接口+实现）
│   ├── component-user/        # 用户管理组件（接口+实现）
│   ├── business-test/         # 业务服务测试
│   ├── component-test/        # 组件单元测试
│   └── backend-test/          # 集成测试（IT）
│
├── web/                       # React 前端
│   ├── package.json
│   ├── vite.config.ts
│   ├── tsconfig.json
│   ├── index.html
│   └── src/                   # app / infra / service / ui 四层
│
├── Documents/                 # 项目文档
│   ├── Sql变更/
│   ├── 需求分析/
│   ├── CodeReview/
│   ├── 测试报告/
│   ├── 提交记录/
│   └── 直播资料/
│
├── .qoder/                    # Qoder AI 编排配置
│   ├── agents/
│   ├── commands/
│   ├── rules/
│   ├── skills/
│   ├── repowiki/
│   └── AGENTS.md
│
├── .gitignore
├── .gitattributes
└── Harness.code-workspace
```

## 后端分层架构

采用 Maven 多模块 + 接口/实现分离的组件化架构，严格遵守单向依赖链：

```
api (Controller) ──→ business (BizService) ──→ component-*/interfaces
                                                    ↓
                                      domain (Entity + Mapper) ←── component-*/implementations
                                           ↑
                                      framework (基础工具类)
```

### 依赖规则

| 层 | 模块 | 职责 | 允许依赖 |
|----|------|------|---------|
| api | harness-api | Controller / Form / 启动入口 | business + component interfaces |
| business | harness-business | BizService 业务编排 | domain + component implementations |
| domain | harness-domain | Entity / Mapper / DO | framework（零外部依赖） |
| component-* | harness-component-* | 可插拔业务组件（接口+实现） | domain + framework |
| framework | harness-framework | 基础工具类（Result、元组） | 无外部依赖 |
