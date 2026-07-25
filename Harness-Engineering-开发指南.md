# Harness Engineering 使用指南

## 核心理念

**Harness Engineering（驾驭工程）** 是一种通过工程手段约束 AI 编码行为的开发范式。本项目正是该思想的完整落地：

| 大模型固有缺陷 | Harness 对策 | 项目中的体现 |
|--------------|-------------|-------------|
| 有自己的编码偏好 | Rule 规范覆盖 | `.qoder/rules/` 下 22 条编码规范 |
| 没有边界意识 | 架构约束 + AGENTS.md 声明 | 分层依赖链、模块职责边界 |
| 会迎合用户 | 文档先行 + 需求确认 | `create-proposal` Skill 强制确认 |
| 在错误方向死磕 | 独立验证（测试 + CodeReview） | 三层测试体系 + deploy-agent |
| 不遵守软约束时无人拦截 | 机器强制质量层（L2） | ArchUnit + Checkstyle + JaCoCo + CI，违规即构建失败 |
| 搭框架不写实现 | Skill 模板驱动完整实现 | 13 个 Skill 覆盖全生命周期 |

**一句话**：不是“使用 AI”，而是“驾驭 AI”——L1 让 AI“尽量写对”，L2 保证“写错了也进不去”。

---

## Harness Engineering 四大支柱

以下四大支柱共同构成完整的 Harness 体系，缺一不可：

| # | 支柱 | 解决的问题 | 核心载体 |
|---|------|-------------|----------|
| 1 | **项目手册（AGENTS.md）** | AI 不知道“本项目怎么写” | `.qoder/AGENTS.md` — 项目声明书（7 节固定结构） |
| 2 | **知识体系** | AI 不理解“业务是什么” | `repowiki/` 本地知识库 + ContextDB 中心化知识库 |
| 3 | **工程门禁** | AI 会忘记/绕过软约束 | L2 硬拦截（ArchUnit + Checkstyle + JaCoCo + CI + CR） |
| 4 | **Skill 体系** | AI 不知道“怎么做” | Skill Hub + 团队自建 Skill — 经验的可执行形态 |

> 知识告诉 Agent“是什么”，规范告诉 Agent“不能做什么”，Skill 告诉 Agent“怎么做”，门禁保证“做错了也进不去”。

---

## 快速入门：新人第一天操作清单

按以下顺序操作，即可完成从 0 到 1 的第一个模块开发：

| 序号 | 操作 | 命令/动作 | 耗时 |
|------|------|----------|------|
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

> 后续章节是上述流程的详细展开。遇到问题时按章节编号查阅即可。

---

## 两层约束体系（Harness 的核心机制）

Harness Engineering 的约束能力由两层协同构成，缺一不可。脚手架在 Phase 0 就把两层一次性铺好。

### L1：AI 规则层（`.qoder/` — Prompt 级软约束）

通过 Prompt 指导 AI 的行为，处理"命名、风格、设计意图"等软约束：

| 资产 | 数量 | 作用 |
|------|------|------|
| `rules/*.mdc` | 22 条 | 编码规范，Prompt 级指导 AI 输出 |
| `repowiki/` | 知识库 | 模块边界、架构设计、编码约定的结构化知识卡，AI 开工前自动检索对齐上下文 |
| `agents/` | 6 个 | 专职 Agent（脚手架/开发/测试/部署/夜间测试/代码审查） |
| `skills/` | 13 个 | 代码生成工作流，确保产出符合规范 |
| `commands/` | 7 个 | 快捷命令（启动/提交/合并） |

> 局限：软约束依赖 AI 自觉。AI 可能"忘记"或"违反"规则——这就需要第二层兜底。

### L2：机器强制层（工具级硬约束）

把"架构分层、代码质量、依赖方向"固化成机器可执行的检查，**违规即构建失败**，与 AI 是否自觉无关：

| 资产 | 位置 | 强制内容 |
|------|------|---------|
| ArchUnit `LayerDependencyTest` | `backend-test/architecture/` | 分层单向依赖：API→Service→Domain，禁止反向/跨层/循环（5 条） |
| ArchUnit `CodeQualityTest` | `backend-test/architecture/` | 禁止硬编码密钥、SQL 拼接、字段可见性等（5 条） |
| Checkstyle `checkstyle.xml` | `backend/config/checkstyle/` | 文件≤300 行、方法≤50 行、参数≤5、嵌套≤3、圈复杂度≤10 等 |
| JaCoCo | `backend/coverage/pom.xml` | 行覆盖率 ≥85% 硬门禁（跨模块合并；排除样板代码） |
| GitHub Actions CI | `.github/workflows/ci.yml` | push/PR 自动跑 `mvn verify` + 前端 `tsc` + `build` |

### 两层协同

```
L1 Skill 执行前读取 Rule → AI 按规范生成代码
       │  即使 AI 违反规则…
       ▼
L2 mvn verify / CI 自动检查 → 违规直接构建失败、无法合并
```

### 前端 L2 增强路径（可选）

当前前端 L2 仅有 `tsc --noEmit` + `npm run build`。建议在第一个业务模块完成后补齐：

| 步骤 | 做什么 |
|------|--------|
| 1 | `tsconfig.json` 开启 `noUnusedLocals` / `noUnusedParameters` |
| 2 | 安装 `eslint` + `typescript-eslint` + `eslint-plugin-boundaries`，配置四层依赖规则 |
| 3 | CI 添加 `npx eslint --max-warnings 0 src/` |

> 空脚手架只有 DashboardPage，过早引入 ESLint + boundaries 会让初始化复杂化，故作为可选增强。

---

## 知识体系：让 Agent 理解业务

AGENTS.md 解决了“怎么写代码”，但解决不了“理解业务”。

> **典型场景**：Agent 接到“只读实例支持云盘加密”需求，但不知道哪些产品形态具备只读实例能力，把所有形态都实现了一遍。这就是缺少业务知识的典型表现。

### 第一层：本地知识库（repowiki — 项目级 / 自动生成）

`repowiki/` 是位于 `.qoder/repowiki/` 的本地知识库，深度分析项目结构和代码实现：

| 特性 | 说明 |
|------|------|
| 一键生成 | 自动分析代码生成架构文档、模块依赖、核心实现说明 |
| 增量更新 | 代码变更时自动检测差异并增量更新知识卡 |
| 开箱即懂 | 新人或新 Agent 无需额外指导，读完知识库即可理解项目 |
| AI 自动检索 | Agent 开工前自动检索相关知识卡，对齐模块边界和编码约定 |

### 第二层：中心化知识库（[ContextDB](https://help.aliyun.com/zh/rds/apsaradb-rds-for-mysql/rds-contextdb-quick-start#section-mod-home-ctx150) — 可进化 / 跨项目共享）

> ⚠️ ContextDB 当前处于邀请测试阶段，需申请开通。

覆盖代码之外的知识，是团队的中心化记忆与知识库：

| 内容 | 示例 |
|------|------|
| 产品形态 / 技术架构 / 业务规则 | “只有 A/B/C 三种形态支持只读实例” |
| 方案决策记录 | “为什么选 X 不选 Y” |
| 业务术语表 / 产品拓扑 | 统一语义，减少 AI 理解偏差 |
| 踩坑沉淀 | “上次 XX 方案失败，原因是...” |

**构建方式**：存量文档提取 + 代码反向沉淀 + 踩坑即沉淀。Agent 通过 Skill 按需检索，跨项目共享。

### 两层协同

```
Repo Wiki 让 Agent 懂项目（代码结构 + 模块边界）
          ↓
ContextDB 让 Agent 懂业务（产品形态 + 业务规则 + 方案决策）
          ↓
前者自动生成，后者靠团队沉淀，两者结合才是完整的知识体系。
```

---

## 工程门禁：软约束升级为硬拦截

AGENTS.md 里的规范本质上是软约束——AI 会忘记、会偷懒跳过。Harness 要做的是用工程化手段把软约束升级为硬门禁。

> **Agent 产出代码的速度快了，门禁就必须更硬——用自动化手段替代人肉 Review 的压力。**

### 六大门禁类型

| 门禁 | 工具 | 拦截机制 |
|------|------|----------|
| **多模型交叉 CR** | CodeReview Agent | 不同模型对同一 MR 独立 CR，交叉验证减少盲区 |
| **Lint 检查** | Checkstyle | 代码风格、命名规范自动检查，不符合直接阻塞 |
| **单文件行数检查** | Checkstyle | 硬约束文件行数上限（≤300 行），超出自动拦截 |
| **圈复杂度检查** | Checkstyle | 方法级圈复杂度超阈值（≤10），阻塞提交 |
| **单测覆盖率** | JaCoCo | 行覆盖率不低于 85%，不达标禁合并 |
| **集成测试** | ArchUnit + CI | 分层约束 + 业务测试纳入 CI，MR 合并前自动验证 |

### 本模板已落地的门禁

详见下方「两层约束体系」的 L2 部分。当团队扩大时，可叠加“多模型交叉 CR”（多个 LLM 对同一变更独立审查，交叉验证减少单一模型盲区）。

---

## Skill 体系：让 Agent 会做事

知识告诉 Agent“是什么”，规范告诉 Agent“不能做什么”，**Skill 告诉 Agent“怎么做”**。

### 第一层：Skill Hub（公司基础设施，本模板未内置，需按团队环境接入）

当团队拥有以下平台时，可通过 MCP/Skill 桥接，Agent 直接操作已有研发基础设施：

| 平台 | 能力 |
|------|------|
| 需求管理（Jira / 禅道） | 查需求、查缺陷、查工作项状态 |
| 知识协作（Confluence / 飞书文档） | 读取/搜索团队知识文档 |
| CI/CD 平台（Jenkins / GitHub Actions） | 触发构建、查流水线状态、查部署结果 |
| 代码托管（GitHub / GitLab） | 提交代码、创建 MR、查评审意见 |

> ℹ️ 本模板未预置 Skill Hub 接入，以上为团队扩展方向建议。

### 第二层：团队自建 Skill

从日常高频操作中提炼，固化标准步骤 → 上传 Skill 中心 → 全员开箱使用：

| 本模板内置 Skill | 用途 |
|-------------------|------|
| `create-table` | 生成建表 SQL |
| `create-domain` | 生成 Entity + Mapper |
| `create-service` | 生成业务层 Service |
| `create-api` | 生成 Controller + Form |
| `create-web-page` | 生成前端 CRUD 页面 |
| `create-service-it-test` | 生成 Service 层集成测试 |
| `create-api-it-test` | 生成 API 层集成测试 |
| `mock-db-data` | 构造测试数据 |
| `query-db` | 测试库只读查询 |
| `review-web` | 前端分层/类型/命名审查 |

### Skill 的价值

```
一个人踩坑总结的最佳实践，固化成 Skill 后全团队受益。
Skill 是团队经验的可执行形态。
```

示例：`/develop-agent` 根据需求复杂度自动选择路径——简单需求直接出方案，复杂需求自动进入 Spec 流程。这些决策逻辑就是团队经验的固化。

---

## 开发全流程

```
Phase 0        Phase 0+           Phase 1         Phase 2          Phase 3
搭建脚手架  →  完善项目手册   →  需求分析     →  全栈 CRUD 开发  →  测试验证
scaffold       AGENTS.md          proposal        develop           test

Phase 4        Phase 5         Phase 6          Phase 7
部署联调   →  Bug 修复     →  代码提交       →  持续守护
deploy         bugfix          git-push          nightly-test
```

---

### Phase 0：搭建工程脚手架

**触发**：`/scaffold-agent`

**参数收集**：

| 参数 | 说明 | 示例 |
|------|------|------|
| 输出目录 | 工程生成的目标路径 | `D:\DEV\CODE\Crm` |
| 项目名 | Java 类名风格 | `Crm` |
| 显示名 | 页面标题 | `CRM 管理系统` |
| 包名 | Java 包名 | `com.crm` |
| 数据库名 | 可选，自动推导 | `crm` |
| 后端端口 | 默认 8080 | `8080` |
| 前端端口 | 默认 3000 | `3000` |

**Agent 自动执行 7 个工作流**：

| # | 工作流 | 产出物 |
|---|--------|--------|
| 1 | 创建目录结构 | 后端多模块 + 前端 4 层 + 文档目录 |
| 2 | 生成后端配置 | 父 pom + 各子模块 pom + application.yml + checkstyle.xml |
| 3 | 生成 Java 基础设施 | 启动类/响应体/异常/基类/测试基类 + ArchUnit 测试 |
| 4 | 生成前端基础设施 | package.json/vite/ts/react 入口/http 客户端 |
| 5 | 包路径与资产验证 | 确认 Java 文件在正确包路径 + L2 资产齐全 |
| 6 | 工程初始化 | 数据库 + .gitignore + ci.yml + .qoder 资产 + 定制 AGENTS.md + 开发指南 |
| 7 | 追加 CRUD（可选） | 按需调用 develop-agent |

> 工作流 6 复制 `.qoder` 资产时会排除旧 `AGENTS.md`，按当前项目参数生成定制版。详见下文「AGENTS.md 编写规范」。

**验证脚手架**：
```powershell
cd {输出目录}\backend
mvn -B clean verify
# 预期：Tests run: 10, Failures: 0, BUILD SUCCESS
```

**产出物**：一个完整的、**开箱即通过质量门**的全栈工程骨架（后端 api/business/domain/framework + 测试模块 + 前端四层 + L2 机器强制层全套）。

---

### Phase 0+：完善项目手册（AGENTS.md）

> **这一步很重要**。脚手架只生成了 AGENTS.md 的骨架基线，你必须在开始业务开发前审阅并补充它——这是后续所有 AI 交互的"方向缰绳"。

`AGENTS.md` 是 L1 AI 规则层的"项目声明书"——AI 每次开工前先读它来建立对项目全貌、边界与约束的认知。本项目的 [`.qoder/AGENTS.md`](.qoder/AGENTS.md) 在 Phase 0 由 `scaffold-agent` 按当前项目参数自动生成。

#### 一、自动生成 vs 手动调整

**脚手架自动生成了什么**

`scaffold-agent` 在 Step C 会按你输入的项目参数（项目名、包名、模块结构）自动生成一份 **定制化的 `.qoder/AGENTS.md`**：

| 自动填充的内容 | 依据 |
|------------------|------|
| 项目名 + 显示名 | `$projectName` / `$displayName` |
| 技术栈 + 版本号 | 固定模板（JDK17 / Spring Boot 3 / MyBatis Plus / React / Vite） |
| Java 包名 + 模块路径 | `$groupId` 派生 |
| 快捷命令 | `mvn verify` / `npm run dev` 等 |
| 7 节骨架结构 | 固定模板（见下文规范） |
| L2 质量门描述 | ArchUnit / Checkstyle / JaCoCo 具体规则 |

**什么需要你自己调整**

自动生成的是 **空骨架基线**，随着项目演进你必须持续调整：

| 时机 | 调整内容 | 示例 |
|------|---------|------|
| 添加业务模块后 | 第 3 节「项目架构」补充新模块说明 | `## component-order` 模块职责 |
| 发现 AI 反复犯同一类错 | 第 4 节「关键约定」新增约束 | "禁止在 Service 中直接 new Entity" |
| 业务规则明确后 | 第 7 节「禁止事项」补充 | "禁止跨店铺查询不带 shopId 过滤" |
| 架构升级 | 更新技术栈 + 依赖方向 | 补充 Redis / RocketMQ 依赖说明 |
| CR 发现共性问题 | 提炼成约定写入 | "所有列表查询必须分页" |

> **重要**：`AGENTS.md` 不是一次性文档。它是随项目演进持续更新的活文档，只有当声明与实际代码一致时，AI 才能给出正确的产出。

#### 二、固定结构（7 节，不可增减或调序）

| # | 章节标题 | 内容要求 | 关键词 |
|---|---------|---------|--------|
| 1 | **项目概述** | 一段话讲清全貌；技术栈版本号；仓库目录树 | "是什么" |
| 2 | **快捷命令** | 构建 / 测试 / 运行的可复制粘贴命令 | "怎么跑" |
| 3 | **项目架构** | 模块依赖关系 + 包结构说明；每个业务模块 1-2 句职责描述 | "哪个模块干什么" |
| 4 | **关键约定** | 本项目特有的规则（非通用编程常识） | "本项目特有" |
| 5 | **开发与验证流程** | 从建表到上线的标准顺序（可引用 Skill 名） | "先做什么再做什么" |
| 6 | **质量检查** | 提交前必须执行的检查命令 + L2 门禁说明 | "提交前干什么" |
| 7 | **禁止事项** | 明确禁止的行为 + 原因 | "不能做 + 为什么" |

#### 三、编写原则

| 推荐写法 | 避免写法 | 原因 |
|-----------|-----------|------|
| 一段话讲清全貌 | 三段背景介绍铺垫 | AI 注意力有限，冗长信息会被稀释 |
| 命令直接可执行（`mvn clean verify`） | "请使用 Maven 进行编译" | AI 会编造命令，直接给确切命令最安全 |
| 用约束（"必须""禁止"） | 用建议（"建议使用统一异常处理"） | AI 会忽略"建议"，只尊重"必须" |
| 禁止项带原因 | 不解释直接禁止 | 不带原因的禁止，AI 会自作主张绕过 |

> 口诀：**能执行就不要描述，能约束就不要建议，禁止就说清楚为什么。**

#### 四、各节写法示例

**第 1 节「项目概述」**：
```markdown
{DisplayName} 是一个基于 Spring Boot 3 + MyBatis Plus + React 的全栈管理系统。
技术栈：JDK 17 | Spring Boot 3.x | MyBatis Plus | MySQL 8 | React 18 | Vite | Ant Design
仓库结构：
backend/  ← Maven 多模块（api / business / domain / framework / coverage）
web/      ← React 前端（app / ui / service / infra 四层）
```

**第 4 节「关键约定」**（只写本项目特有的，每条必须是约束句式）：
```markdown
- 所有列表查询**必须分页**，禁止无条件 selectAll（原因：单表数据量均超 10w）
- 订单状态变更**必须走状态机**，禁止直接 setStatus（原因：防止非法状态跳转）
- 金额字段统一用 BigDecimal，禁止 double/float（原因：精度丢失）
```

**第 7 节「禁止事项」**（每条必须含"禁止什么" + "为什么"）：
```markdown
- 禁止在 Service 中直接 new Entity（原因：审计字段由 MyBatis 自动填充，手动 new 会丢失）
- 禁止跨店铺查询不带 shopId 过滤（原因：多租户数据隔离）
- 禁止前端直接调用 infra/http.ts（原因：必须走 service 层，维护四层依赖方向）
```

#### 五、持续迭代与常见误区

**维护纪律**：

| 触发时机 | 动作 | 谁来做 |
|---------|------|--------|
| Agent 犯错时 | 补上对应约束 | 开发者本人 |
| CR 发现共性问题 | 提炼规则写入 | 组件 Owner |
| 架构变更时 | 同步更新结构说明 | 架构师 |
| 新增业务模块 | 第 3 节补充模块职责 | develop-agent 执行者 |

> 变更纪律：对 `AGENTS.md` 的修改**走与代码同一套 CR 流程**，由组件 Owner 审核。

**常见误区**：

| 误区 | 正确做法 |
|------|----------|
| "生成好就不用管了" | 必须随项目演进更新 |
| "写得越详细越好" | 简洁为王，冗长会稀释 AI 注意力 |
| "通用规则也写进去" | 只写本项目特有的，通用规则放 `.qoder/rules/` |
| "禁止项不写原因" | 必须写原因，否则 AI 会破例 |

---

### Phase 1：需求分析（文档先行）

**触发**：`/create-proposal`

```
你：/create-proposal
你：我需要一个"订单管理"模块，支持创建订单、查询列表、修改状态、删除。
    字段：订单编号、客户名称、金额、状态（待付款/已付款/已发货/已完成）、备注。
```

**AI 自动执行**：澄清需求边界 → 确认后生成 6 章节文档（背景/功能清单/涉及模块/技术方案/数据库变更/接口设计）

**输出**：`Documents/需求分析/需求/{timestamp}-订单管理模块.md`

> **为什么先做这步**：大模型有"迎合用户"的缺陷——你说什么它就做什么。需求文档相当于"方向缰绳"，确保后续代码生成在正确轨道上。

---

### Phase 2：全栈 CRUD 开发

**触发**：`/develop-agent`

```
你：/develop-agent
你：根据需求文档，开发"订单管理"模块。实体名：Order
    字段：orderNo, customerName, amount(DECIMAL), status(VARCHAR), remark
```

**Agent 按顺序调用 Skill**：

```
create-table → create-domain → create-component(可选) → create-service → create-api → create-web-page
```

| Skill | 产出 | 自动读取的 Rule |
|-------|------|----------------|
| create-table | 建表 SQL | 内置模板 |
| create-domain | Entity + Mapper | java-domain-layer.mdc |
| create-component | 独立业务组件（可选） | java-component-layer.mdc |
| create-service | BizService 类 | java-service-layer.mdc |
| create-api | Controller + Form | java-api-layer.mdc + java-api-logging.mdc |
| create-web-page | 前端 Service + Page + 路由 | web-page-layer.mdc + web-layer.mdc |

**后续操作**：
```powershell
# 执行建表 SQL（或使用 /mock-db-data）
source Documents/Sql变更/{date}/step0_create_order.sql;

# 编译验证
cd backend
mvn clean compile -pl api -am
```

**单独调用**：`/create-table` / `/create-domain` / `/create-service` / `/create-api` / `/create-web-page`

---

### Phase 3：测试验证

**触发**：`/integration-test-agent`

```
你：/integration-test-agent
你：为 Order 执行 Service 测试
```

**Agent 编排**：检查测试类是否存在 → 不存在则生成 → 编译 → 执行 → 解析结果 → 输出报告

**三层测试体系**：

| 测试层 | 模块 | 验证内容 | 触发示例 |
|--------|------|---------|---------|
| 组件单元测试 | component-test | 组件内单个方法逻辑（Mock） | `mvn test -pl component-test` |
| Service 集成测试 | business-test | BizService + 数据库交互 | "为 Order 执行 Service 测试" |
| API 集成测试 | backend-test | HTTP 端点请求/响应 | "为 Order 执行 API 测试" |

**测试数据管理**（setup.sql / verify.sql 模式）：
```
backend/business-test/src/test/resources/testcases/service/order/
├── create_valid/
│   ├── setup.sql      ← 测试前插入数据
│   └── verify.sql     ← 测试后验证数据
└── ...
```

**component-test 使用条件**：
- 已用 `create-component` 创建了 `component-{name}` 模块
- 组件有超出简单 CRUD 的逻辑（价格计算/状态机/规则引擎）
- 希望不启动 Spring 容器快速验证

```java
// 纯 JUnit + Mockito，无需 Spring
@ExtendWith(MockitoExtension.class)
class OrderPriceCalculatorTest {
    @Mock private OrderMapper orderMapper;
    @InjectMocks private OrderPriceCalculator calculator;

    @Test
    void should_apply_discount_when_vip() {
        when(orderMapper.selectById(1L)).thenReturn(mockOrder(100.0));
        assertEquals(80.0, calculator.calculateFinalPrice(1L, true));
    }
}
```

> component-test 只测组件内部逻辑。如果组件只做简单 CRUD 透传，business-test 已足够。

---

### Phase 4：部署联调

**触发**：`/deploy-agent`（完整构建）或 `/start-all`（快速启动）

| 方式 | 命令 | 说明 |
|------|------|------|
| 完整构建 | `/deploy-agent` | 打包前端 → 打包后端 → 启动服务 → 浏览器验证 |
| 快速启动 | `/start-all` | 同时启动后端 `spring-boot:run` + 前端 `npm run dev` |
| 单独启动 | `/start-server` / `/start-web` | 只启动一端 |

---

### Phase 5：Bug 修复

**触发**：`/create-bugfix`

```
你：/create-bugfix
你：删除按钮点击后页面没有刷新数据。
```

**AI 四步流程**：定位 → 分析 → ⚠️ 暂停确认方案 → 修复 → 验证

**输出**：`Documents/需求分析/BugFix/{timestamp}-bugfix-{简述}.md`

> 关键：AI 分析完根因后会暂停，你确认方案后才动代码。

---

### Phase 6：代码提交

**触发**：`/git-push`

Agent 自动：获取 commit 信息 → 生成提交记录文档 → amend → push

其他命令：`/git-commit-all` | `/git-commit-session` | `/git-merge-master`

---

### Phase 7：持续守护

**触发**：`/nightly-test-agent`

| 子命令 | 说明 |
|--------|------|
| `setup` | 注册 Windows 定时任务，每日凌晨 1:00 自动执行 |
| `run` | 手动触发立即执行 |
| `status` | 查看定时任务状态 |

**产出**：`Documents/测试报告/综合测试/{timestamp}-综合测试报告.md`（自动清理 30 天前报告）

---

## 架构决策指南（经验补充）

以下是工程实践中常见的决策点，脚手架不强制，经验供参考。

### 一、何时抽取 component 模块

| 场景 | 放在 business | 抽为 component |
|------|----------------|------------------|
| 简单 CRUD（无额外逻辑） | ✅ | ✘ |
| 有复杂业务规则（价格策略/审批流/状态机） | ✘ | ✅ |
| 多个 BizService 需要复用同一块逻辑 | ✘ | ✅ |
| 将来可能拆为独立微服务 | ✘ | ✅ |

> 口诀：**先放 business，感受到膨胀再抽离**。典型信号：Service 超 200 行、或多个 Service 重复同一段逻辑。

### 二、数据库迁移策略

当前使用 `Documents/Sql变更/` 手动管理。多人协作时建议引入 Flyway：

```xml
<!-- domain/pom.xml -->
<dependency>
    <groupId>org.flywaydb</groupId>
    <artifactId>flyway-core</artifactId>
</dependency>
```

迁移脚本放置于 `backend/domain/src/main/resources/db/migration/V1__create_xxx.sql`，应用启动时自动执行。

### 三、覆盖率 85% 门禁的 excludes 哲学

`coverage/pom.xml` 排除以下代码不计入覆盖率：

| 排除项 | 原因 |
|---------|------|
| `*Application*` | 启动类只有 `main()` |
| `entity/**` / `form/**` / `common/**` | 纯数据载体，无逻辑 |
| `mapper/**` / `extra/**` | MyBatis 接口，框架动态代理 |
| `framework/**` | 工具类，极简单且稳定 |

原则：**只对含判断/计算/编排逻辑的代码要求 85%**。新增 Service/Controller/Component 自动纳入门禁，新增 Entity/Form/Mapper 自动被排除。

### 四、no_hardcoded_secrets 的边界

ArchUnit 只能检测 `final String` 字段 + 名称含 password/secret/apikey/token。实际防线是多层的：
1. **L1**：`code-security-basics.mdc` 告诉 AI 禁止硬编码
2. **L2**：ArchUnit 拦截最常见的常量形式
3. **配置层**：`application.yml` 使用 `${DB_PASSWORD:}` 占位符

团队扩大后建议引入 [git-secrets](https://github.com/awslabs/git-secrets) 或 [trivy](https://github.com/aquasecurity/trivy) 做 pre-commit 扫描。

### 五、补充建议

**`.editorconfig`**（建议在项目根目录添加）：
```ini
root = true
[*]
charset = utf-8
indent_style = space
indent_size = 4
end_of_line = lf
insert_final_newline = true
[*.{ts,tsx,js,jsx,json,css,html}]
indent_size = 2
```

**PowerShell 平台限制**：`scaffold-agent` 生成脚本依赖 Windows PowerShell 5.1。跨平台团队需安装 PowerShell Core 7+。生成出的工程本身跨平台（Maven + npm）。
