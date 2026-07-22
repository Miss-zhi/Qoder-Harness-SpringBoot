# Harness Engineering 新人 AI 编程入门教学

## 确认：本项目就是 Harness Engineering

**Harness Engineering（驾驭工程）** 是一种通过工程手段约束 AI 编码行为的开发范式。本项目正是该思想的完整落地：

| 大模型固有缺陷 | Harness 对策 | 项目中的体现 |
|--------------|-------------|-------------|
| 有自己的编码偏好 | Rule 规范覆盖 | `.qoder/rules/` 下 22 条编码规范 |
| 没有边界意识 | 架构约束 + AGENTS.md 声明 | 分层依赖链、模块职责边界 |
| 会迎合用户 | 文档先行 + 需求确认 | `create-proposal` Skill 强制确认 |
| 在错误方向死磕 | 独立验证（测试 + CodeReview） | 三层测试体系 + deploy-agent |
| 不遵守软约束时无人拦截 | 机器强制质量层（L2） | ArchUnit + Checkstyle + JaCoCo + CI，违规即构建失败 |
| 搭框架不写实现 | Skill 模板驱动完整实现 | 13 个 Skill 覆盖全生命周期 |

**核心理念**：不是"使用 AI"，而是"驾驭 AI"——通过架构约束、规范覆盖、独立验证三重缰绳，再加上**机器强制质量层（L2）**兜底，让 AI 输出可控、可靠、可验证。即使 AI 不遵守软约束，机器层也会在 `mvn verify` / CI 阶段自动拦截。

---

## 全景流程图

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    Harness Engineering 开发全流程                         │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  Phase 0        Phase 1         Phase 2          Phase 3               │
│  搭建脚手架  →  需求分析     →  全栈 CRUD 开发  →  测试验证            │
│  scaffold       proposal        develop           test                  │
│                                                                         │
│  Phase 4        Phase 5         Phase 6          Phase 7               │
│  部署联调   →  Bug 修复     →  代码提交       →  持续守护              │
│  deploy         bugfix          git-push          nightly-test          │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## Phase 0：搭建工程脚手架

### 目标
从零生成一个标准化的全栈多模块工程骨架。

### 用什么做
- **工具**：Qoder IDE 中的 `scaffold-agent`（自定义 SubAgent）
- **触发方式**：在 Qoder 对话框输入 `/scaffold-agent`

### 怎么做

**Step 1：启动 scaffold-agent**
```
你：/scaffold-agent
```

**Step 2：回答参数收集问题**

Agent 会询问以下参数：

| 参数 | 说明 | 示例 |
|------|------|------|
| 输出目录 | 工程生成的目标路径 | `D:\DEV\CODE\Crm` |
| 项目名 | Java 类名风格 | `Crm` |
| 显示名 | 页面标题 | `CRM 管理系统` |
| 包名 | Java 包名 | `com.crm` |
| 数据库名 | 可选，自动推导 | `crm` |
| 后端端口 | 默认 8080 | `8080` |
| 前端端口 | 默认 3000 | `3000` |

**Step 3：Agent 自动执行 7 个工作流**

| # | 工作流 | 产出物 |
|---|--------|--------|
| 1 | 创建目录结构 | 后端多模块 + 前端 4 层 + 文档目录 + `config/checkstyle` / `architecture` / `.github/workflows` |
| 2 | 生成后端配置 | 父 pom（挂 Checkstyle + JaCoCo）+ 各子模块 pom + application.yml + checkstyle.xml |
| 3 | 生成 Java 基础设施 | 启动类/响应体/异常/实体基类/分页/元组/测试基类 + 2 个 ArchUnit 测试 + archunit.properties |
| 4 | 生成前端基础设施 | package.json/vite/ts/react 入口/http 客户端/Dashboard |
| 5 | 包路径与资产验证 | 确认 Java 文件在正确包路径下 + 机器强制层（L2）资产齐全 |
| 6 | 工程初始化 | 创建数据库 + .gitignore + ci.yml + 复制 .qoder 资产（排除旧 AGENTS.md）+ 生成定制 AGENTS.md + 后续操作指南 |
| 7 | 追加 CRUD（可选） | 按需调用 develop-agent 生成第一个业务模块 |

> 注：工作流 2/3/5 会自动植入**机器强制质量层（L2）**：ArchUnit 分层/质量测试、Checkstyle 风格门、JaCoCo 覆盖率报告、GitHub Actions CI。详见下文「两层约束体系」。

> 注：工作流 6 复制 `.qoder` 资产时会**排除模板项目专属的旧 `AGENTS.md`**（其内容硬编码了 Harness/记忆管理/用户管理），随后由 scaffold-agent **按当前项目参数生成一份干净的定制 `AGENTS.md`**（项目名/包名/模块结构均取自你的输入）。新工程初始无业务模块，待 Phase 2 用 develop-agent 添加。

**Step 4：验证脚手架（含质量门）**
```powershell
# 后端：一条命令跑完 Checkstyle + ArchUnit + JaCoCo 质量门
cd {输出目录}\backend
mvn -B clean verify
# 预期：Tests run: 10, Failures: 0 与 BUILD SUCCESS

# 前端：启动开发服务
cd {输出目录}\web
npm install
npm run dev
```

> 为什么用 `mvn verify` 而非 `install -DskipTests`：`verify` 会触发本工程自带的机器强制质量层（ArchUnit 分层/质量测试 + Checkstyle 风格门 + JaCoCo 报告）。跳过测试就失去了质量门的意义。

### 产出物
一个完整的、可编译运行、**开箱即通过质量门**的全栈工程骨架，包含：
- 后端：api / business / domain / framework + 测试模块
- 前端：app / ui / service / infra 四层
- 文档：Documents/ 目录结构
- AI 配置：.qoder/ 目录（rules / skills / agents / commands）+ 按当前项目定制生成的 `.qoder/AGENTS.md`
- **机器强制层（L2）**：ArchUnit 测试（分层 5 条 + 质量 5 条）、Checkstyle 风格门、JaCoCo 覆盖率报告、`.github/workflows/ci.yml`

---

## Phase 1：需求分析（文档先行）

### 目标
在写任何代码之前，先生成结构化的需求设计文档，避免 AI 方向性错误。

### 用什么做
- **工具**：`create-proposal` Skill
- **触发方式**：在 Qoder 对话框输入 `/create-proposal`

### 怎么做

**Step 1：描述需求**
```
你：/create-proposal
你：我需要一个"订单管理"模块，支持创建订单、查询订单列表、修改订单状态、删除订单。
    订单包含：订单编号、客户名称、金额、状态（待付款/已付款/已发货/已完成）、备注。
```

**Step 2：AI 澄清需求**

AI 会与你确认：
- 需求边界（做什么/不做什么）
- 核心术语定义
- 涉及的模块和表

**Step 3：AI 生成需求文档**

确认后，AI 自动生成包含 6 个标准章节的文档：
1. 背景与目标
2. 功能清单（含优先级）
3. 涉及模块（后端/前端/数据库）
4. 技术方案
5. 数据库变更（具体 SQL）
6. 接口设计（RESTful 格式）

**Step 4：输出位置**
```
Documents/需求分析/需求/20260720-143000-订单管理模块.md
```

### 为什么先做这步
> Harness 工程的核心原则：**文档先行，确认再动手**。
> 大模型有"迎合用户"的缺陷——你说什么它就做什么，哪怕方向是错的。
> 需求文档相当于给 AI 套上"方向缰绳"，确保后续所有代码生成都在正确的轨道上。

---

## Phase 2：全栈 CRUD 开发

### 目标
根据需求文档，一键生成从数据库到前端页面的完整 CRUD 模块。

### 用什么做
- **工具**：`develop-agent`（全栈 CRUD 编排 Agent）
- **触发方式**：`/develop-agent`
- **内部编排**：按顺序调用 5~6 个 Skill

### 怎么做

**Step 1：启动 develop-agent**
```
你：/develop-agent
你：根据刚才的需求文档，开发"订单管理"模块。
    实体名：Order
    字段：orderNo(订单编号), customerName(客户名称), amount(金额,DECIMAL), status(状态,VARCHAR), remark(备注)
```

**Step 2：Agent 按顺序调用 Skill**

```
┌────────────────────────────────────────────────────────────────┐
│  develop-agent 编排流程                                         │
├────────────────────────────────────────────────────────────────┤
│                                                                │
│  Skill 1: create-table                                         │
│  → 生成建表 SQL 脚本                                            │
│  → 输出: Documents/Sql变更/20260720/step0_create_order.sql      │
│      ↓                                                         │
│  Skill 2: create-domain                                        │
│  → 生成 Entity + Mapper                                        │
│  → 输出: domain/entity/OrderEntity.java                         │
│  → 输出: domain/mapper/OrderMapper.java                         │
│      ↓                                                         │
│  Skill 2.5: create-component（可选）                            │
│  → 如需封装独立业务领域                                          │
│  → 输出: component-order/ 模块                                  │
│      ↓                                                         │
│  Skill 3: create-service                                       │
│  → 生成 Service 类                                              │
│  → 输出: business/service/OrderService.java                     │
│      ↓                                                         │
│  Skill 4: create-api                                           │
│  → 生成 Controller + Form                                       │
│  → 输出: api/controller/OrderController.java                    │
│  → 输出: api/form/OrderCreateForm.java                          │
│  → 输出: api/form/OrderUpdateForm.java                          │
│      ↓                                                         │
│  Skill 5: create-web-page                                      │
│  → 生成前端 Service + UI 页面 + 路由                             │
│  → 输出: web/src/service/orderService.ts                        │
│  → 输出: web/src/ui/pages/OrderPage.tsx                         │
│  → 更新: web/src/app/App.tsx（路由 + 菜单）                     │
│                                                                │
└────────────────────────────────────────────────────────────────┘
```

**Step 3：执行建表 SQL**
```sql
-- 在 MySQL 中执行生成的建表脚本
source Documents/Sql变更/20260720/step0_create_order.sql;
```
或使用 `query-db` / `mock-db-data` Skill 辅助操作数据库。

**Step 4：编译验证**
```powershell
cd backend
mvn clean compile -pl api -am
```

### 每一步的规范保障

| Skill | 自动读取的 Rule | 约束内容 |
|-------|----------------|---------|
| create-table | 内置模板 | 字段顺序、COMMENT、版权注释 |
| create-domain | java-domain-layer.mdc | Entity 继承 BaseEntity、Mapper 注解方式 |
| create-component | java-component-layer.mdc | 接口/实现分离、package-private 实现类 |
| create-service | java-service-layer.mdc | 参数基础类型、禁止 DTO、Early Return |
| create-api | java-api-layer.mdc + java-api-logging.mdc | RESTful、Form 表单、请求日志 |
| create-web-page | web-page-layer.mdc + web-layer.mdc + react-typescript.mdc | 四层架构、禁止 any、Modal 表单 |

### 也可以单独调用某个 Skill

如果只需要某一层，可以单独触发：
```
你：/create-table       -- 只生成建表 SQL
你：/create-domain      -- 只生成 Entity + Mapper
你：/create-service     -- 只生成 Service
你：/create-api         -- 只生成 Controller
你：/create-web-page    -- 只生成前端页面
```

---

## Phase 3：测试验证

### 目标
为生成的代码编写并执行集成测试，确保功能正确。

### 用什么做
- **工具**：`integration-test-agent`（测试编排 Agent）
- **触发方式**：`/integration-test-agent`
- **内部 Skill**：`create-service-it-test` / `create-api-it-test`

### 怎么做

**Step 1：发起测试指令**
```
你：/integration-test-agent
你：为 Order 执行 Service 测试
```

**Step 2：Agent 自动编排**
```
解析指令 → 识别 type=service, target=Order
    ↓
检查测试类是否存在
    ├── 不存在 → 调用 create-service-it-test Skill 生成
    └── 存在 → 跳过
    ↓
编译依赖 → mvn compile -pl business-test -am
    ↓
执行测试 → mvn verify -pl business-test -am
    ↓
解析结果 → 提取通过/失败/错误数
    ↓
生成报告 → Documents/测试报告/Service测试/{timestamp}-service-test-report.md
```

**Step 3：查看测试报告**

报告自动输出到 `Documents/测试报告/` 目录，包含：
- 测试概要（总数/通过/失败/耗时）
- 测试结果明细
- 失败详情（期望值 vs 实际值 + 堆栈）

### 三层测试体系

| 测试层 | 模块 | 触发指令示例 | 验证内容 |
|--------|------|-------------|---------|
| 组件单元测试 | component-test | 在组件模块内 `mvn test` | 单个组件方法逻辑 |
| Service 集成测试 | business-test | "为 Order 执行 Service 测试" | 业务方法 + 数据库交互 |
| API 集成测试 | backend-test | "为 Order 执行 API 测试" | HTTP 端点 + 请求/响应 |

### 测试数据管理

测试使用 `setup.sql` / `verify.sql` 模式：
```
backend/business-test/src/test/resources/testcases/service/order/
├── create_valid/
│   ├── setup.sql      ← 测试前插入数据
│   └── verify.sql     ← 测试后验证数据
├── update_valid/
│   ├── setup.sql
│   └── verify.sql
└── ...
```

---

## Phase 4：部署联调

### 目标
构建前后端、启动服务、浏览器验证页面正常。

### 用什么做
- **工具**：`deploy-agent`（构建部署 Agent）
- **触发方式**：`/deploy-agent`
- **快捷命令**：`/start-all`（仅启动，不打包）

### 怎么做

**方式一：完整构建部署**
```
你：/deploy-agent
```
Agent 按顺序执行：
1. 打包前端：`cd web && npm install && npm run build`
2. 打包后端：`cd backend && mvn package -pl api -am`
3. 启动服务：后端 8080 + 前端 3000
4. 浏览器验证：打开 `http://localhost:3000` 截图确认

**方式二：快速启动开发环境**
```
你：/start-all
```
同时启动后端（`mvn spring-boot:run`）和前端（`npm run dev`），适合日常开发调试。

**方式三：单独启动**
```
你：/start-server    -- 只启动后端
你：/start-web       -- 只启动前端
```

---

## Phase 5：Bug 修复

### 目标
当发现 Bug 时，按标准化四步流程修复，确保不引入回归。

### 用什么做
- **工具**：`create-bugfix` Skill
- **触发方式**：`/create-bugfix`

### 怎么做

**Step 1：描述 Bug**
```
你：/create-bugfix
你：订单列表页面点击"删除"按钮后，页面没有刷新数据，需要手动 F5 才能看到变化。
```

**Step 2：AI 四步修复流程**
```
定位（Locate）→ 复现 Bug，找到根因文件和行号
    ↓
分析（Analyze）→ 评估影响范围，设计修复方案
    ↓  ← ⚠️ 此处暂停，向你确认方案后才继续
修复（Fix）→ 实施代码修改
    ↓
验证（Verify）→ 编译 + 测试 + 回归验证
```

**Step 3：输出修复记录**
```
Documents/需求分析/BugFix/20260720-150000-bugfix-删除后未刷新.md
```

### 关键约束
- **必须确认才修复**：AI 分析完根因后，会先告诉你问题和方案，你确认后才动代码
- **修复记录可追溯**：每次修复都有完整文档记录

---

## Phase 6：代码提交

### 目标
将变更提交到 Git 并生成提交记录文档。

### 用什么做
- **工具**：`git-push` 命令
- **触发方式**：`/git-push`

### 怎么做

```
你：/git-push
```

Agent 自动执行：
1. 获取最新 commit 信息
2. 获取变更文件清单
3. 生成提交记录文档 → `Documents/提交记录/{timestamp}-push-{简述}.md`
4. 将文档追加到 commit（`git commit --amend`）
5. 推送到远程仓库（`git push`）

### 其他 Git 命令

| 命令 | 用途 |
|------|------|
| `/git-commit-all` | 暂存所有变更并提交 |
| `/git-commit-session` | 提交当前会话的变更 |
| `/git-merge-master` | 合并到 master 分支 |

---

## Phase 7：持续守护

### 目标
每日自动执行全量测试，守护代码质量。

### 用什么做
- **工具**：`nightly-test-agent`（夜间自动测试 Agent）
- **触发方式**：`/nightly-test-agent`

### 怎么做

**注册定时任务（一次性）：**
```
你：/nightly-test-agent setup
```
注册 Windows 定时任务，每日凌晨 1:00 自动执行全部测试。

**手动触发：**
```
你：/nightly-test-agent run
```

**查看状态：**
```
你：/nightly-test-agent status
```

### 产出物
- `Documents/测试报告/综合测试/{timestamp}-综合测试报告.md`
- 自动清理 30 天前的过期报告

---

## 两层约束体系（Harness 的核心机制）

Harness Engineering 的约束能力由两层协同构成，缺一不可。脚手架在 Phase 0 就把两层一次性铺好：

### 第一层：AI 规则层（`.qoder/` — Prompt 级软约束）

通过 Prompt 指导 AI 的行为，处理"命名、风格、设计意图"等软约束：

| 资产 | 数量 | 作用 |
|------|------|------|
| `rules/*.mdc` | 22 条 | 编码规范，Prompt 级指导 AI 输出 |
| `agents/` | 6 个 | 专职 Agent（脚手架/开发/测试/部署/夜间测试/代码审查） |
| `skills/` | 13 个 | 代码生成工作流，确保产出符合规范 |
| `commands/` | 7 个 | 快捷命令（启动/提交/合并） |

> 局限：软约束依赖 AI 自觉。AI 可能"忘记"或"违反"规则——这就需要第二层兜底。

### 第二层：机器强制层（L2 — 工具级硬约束）

把"架构分层、代码质量、依赖方向"固化成机器可执行的检查，**违规即构建失败**，与 AI 是否自觉无关：

| 资产 | 位置 | 强制内容 |
|------|------|---------|
| ArchUnit `LayerDependencyTest` | `backend-test/architecture/` | 分层单向依赖：API→Service→Domain，禁止反向/跨层/循环（5 条） |
| ArchUnit `CodeQualityTest` | `backend-test/architecture/` | 禁止硬编码密钥、SQL 拼接、字段可见性等（5 条） |
| Checkstyle `checkstyle.xml` | `backend/config/checkstyle/` | 文件≤300 行、方法≤50 行、参数≤5、嵌套≤3、魔法数等 |
| JaCoCo | 父 pom | 覆盖率报告（`prepare-agent` + `report`，暂不设阈值门禁） |
| GitHub Actions CI | `.github/workflows/ci.yml` | push/PR 自动跑 `mvn verify` + 前端 `tsc` + `build` |

### 两层如何协同

```
┌──────────────────────────────────────────────────────────┐
│  L1 AI 规则层（软约束）                                    │
│  Skill 执行前读取 Rule → AI 按规范生成代码                 │
│         │  即使 AI 违反规则…                              │
│         ▼                                                 │
│  L2 机器强制层（硬约束）                                   │
│  mvn verify / CI 自动检查 → 违规直接构建失败、无法合并      │
└──────────────────────────────────────────────────────────┘
```

> **一句话**：L1 让 AI"尽量写对"，L2 保证"写错了也进不去"。这正是"驾驭 AI"而非"信任 AI"的工程本质。

---

## 辅助工具速查

### 数据库操作

| Skill | 用途 | 触发 |
|-------|------|------|
| `query-db` | 只读查询数据库 | `/query-db` |
| `mock-db-data` | 构造/清理测试数据 | `/mock-db-data` |

### 代码审查

| 工具 | 用途 | 触发 |
|------|------|------|
| `review-web` | 审查前端代码分层合规性 | `/review-web` |
| CodeReview Agent | 独立审查 AI 输出质量 | 由 Qoder 自动触发 |

---

## 新人第一天操作清单

按以下顺序操作，即可完成从 0 到 1 的第一个模块开发：

| 序号 | 操作 | 命令/动作 | 耗时参考 |
|------|------|----------|---------|
| 1 | 搭建脚手架 | `/scaffold-agent` | 5~10 min |
| 2 | 验证工程可运行 | `/start-all` → 浏览器访问 | 2 min |
| 3 | 写需求文档 | `/create-proposal` | 3~5 min |
| 4 | 确认需求无误 | 阅读文档，与 AI 确认 | 2 min |
| 5 | 全栈 CRUD 开发 | `/develop-agent` | 5~8 min |
| 6 | 执行建表 SQL | 手动或 `/mock-db-data` | 1 min |
| 7 | 编译验证 | `mvn compile` | 1 min |
| 8 | 启动联调 | `/start-all` → 浏览器验证 | 2 min |
| 9 | 生成测试 | `/integration-test-agent` | 3~5 min |
| 10 | 提交代码 | `/git-push` | 1 min |

**总计：约 25~37 分钟，完成一个完整业务模块从需求到上线的全流程。**

---

## 核心思想总结

```
┌─────────────────────────────────────────────────────┐
│           Harness Engineering 三重缰绳               │
├─────────────────────────────────────────────────────┤
│                                                     │
│  1. 架构约束（Architecture Constraint）              │
│     → Maven 多模块分层 + 前端四层                    │
│     → AI 只能在指定层写指定类型的代码                 │
│                                                     │
│  2. 规范覆盖（Rule Override）                        │
│     → 22 条 Rule 覆盖大模型的编码偏好                │
│     → 每个 Skill 执行前强制读取对应 Rule             │
│                                                     │
│  3. 独立验证（Independent Verification）             │
│     → 三层测试体系自动验证代码正确性                  │
│     → CodeReview Agent 独立审查                     │
│     → 夜间全量测试持续守护                           │
│                                                     │
│  4. 机器强制（Machine Enforcement / L2）            │
│     → ArchUnit + Checkstyle 违规即构建失败           │
│     → CI 自动拦截不合规代码入库                     │
│     → 与 AI 是否自觉无关，硬约束兜底              │
│                                                     │
└─────────────────────────────────────────────────────┘
```

**记住**：Harness 不是让你"更快地写代码"，而是让你"更可控地与 AI 协作"。
每一步都有确认、有规范、有验证——这就是驾驭 AI 的工程化方法。
