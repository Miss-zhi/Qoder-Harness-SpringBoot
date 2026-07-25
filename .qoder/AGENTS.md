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
│   ├── pom.xml                # 聚合父 POM（scaffold-backend，声明 7 个子模块）
│   ├── api/                   # Controller + Form + ScaffoldApplication 启动入口
│   ├── business/              # BizService 业务编排（组合各 component 完成跨领域用例）
│   ├── component-{name}/      # 业务组件（interfaces 契约 + implementations 实现）——按需创建，如 component-user
│   ├── domain/                # BaseEntity + 分页对象 + Mapper
│   ├── framework/             # 基础工具模块（Result / Tuple2，零外部依赖）
│   ├── business-test/         # business（BizService 编排层）集成测试（IT）
│   ├── backend-test/          # api 层集成测试（IT）+ 架构合规测试（ArchUnit）
│   ├── component-test/        # component-* 业务组件单元测试目录（占位，未纳入聚合 modules）
│   ├── coverage/              # JaCoCo 跨模块覆盖率聚合 + 85% 硬门禁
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

## 快捷命令

> Windows PowerShell 用 `;` 分隔命令（不支持 `&&`）。以下命令均可直接复制执行。

### 构建

```powershell
cd backend; mvn clean verify                          # 后端全量构建 + 触发 L2 质量门（提交前必跑）
cd backend; mvn install -D"maven.test.skip=true" -q   # 后端快速编译，跳过测试模块
cd web; npm install; npm run build                    # 前端依赖安装 + tsc 类型检查 + 生产构建
```

### 测试

```powershell
cd backend; mvn test                        # 后端全部测试
cd backend; mvn -pl business-test -am test  # 仅 Service 层集成测试（IT）
cd backend; mvn -pl backend-test -am test   # 仅 API 层集成测试 + ArchUnit 架构合规测试
cd web; npx tsc --noEmit                     # 前端类型检查
```

### 运行

```powershell
# 后端 Spring Boot（默认端口 8080）：先 install 编译子模块依赖，再进入 api 子模块启动
cd backend; mvn install -D"maven.test.skip=true" -q; cd api; mvn spring-boot:run

# 前端 Vite 开发服务器（默认端口 5173，代理 /api 到 8080）
cd web; npm run dev
```

> 数据库默认连接 `jdbc:mysql://localhost:3306/scaffold_db`，启动后端前需保证 MySQL 8.0 已就绪。

## 后端分层架构

采用**组件化模块化单体**（Component-Based Modular Monolith）：单体部署，内部按业务领域拆成可独立编译的组件模块，模块间只通过接口契约通信。严格遵守单向依赖链（由 `backend-test` 的 ArchUnit 分层测试强制校验）：

```
api (Controller/Form)
  └─→ business (BizService 业务编排：组合组件与领域完成用例)
        ├─→ component-{name} (业务组件，仅暴露 interfaces 契约)
        │        └─→ domain (Entity + Mapper)
        └─→ domain (Entity + Mapper)
                     ↓
              framework (Result / Tuple2 等基础工具，被各层共享)
```

`api` 除依赖 `business` 外也直接依赖 `framework`；`domain` 依赖 `framework` 与 MyBatis。测试模块 `business-test` 依赖 `business`，`backend-test` 依赖 `api`。

> `component-*` 为**按需创建**的业务组件模块（当前脚手架尚未内置，用 `create-component` skill 生成）。`business` 是**薄编排层**，本身不沉淀领域逻辑；真正的领域能力沉到各 `component-*` 中。

### 依赖规则

| 层 | 模块 | 职责 | 允许依赖 |
|----|------|------|---------|
| api | scaffold-api | Controller / Form / 启动入口 | business + framework + spring-boot-starter-web |
| business | scaffold-business | BizService 业务编排（组合组件/领域） | component.interfaces + domain + framework |
| component-{name} | scaffold-component-{name} | 业务组件（interfaces 契约 + implementations 实现）·按需创建 | domain + framework + 其他组件的 interfaces |
| domain | scaffold-domain | Entity / Mapper / DO | framework + MyBatis |
| framework | scaffold-framework | 基础工具类（Result、Tuple2） | 无外部依赖 |
| business-test | scaffold-business-test | business 编排层集成测试（IT） | business + spring-boot-starter-test |
| backend-test | scaffold-backend-test | api 层集成测试 + 架构合规测试 | api + spring-boot-starter-test |
| component-test | （占位目录，未纳入聚合） | component-* 业务组件单元测试 | 对应 component + JUnit + Mockito |
| coverage | scaffold-coverage | JaCoCo 跨模块覆盖率聚合 + 85% 硬门禁 | api + business + domain + framework（仅读取 class + exec） |

## 关键约定

本项目特有的约束（详细规则见 `.qoder/rules/`，随对话自动生效）：

- **版权头必加**：所有代码文件（`.java`/`.ts`/`.tsx`/`.xml`/`.yml` 等）顶部必须有统一版权注释。
- **分层单向依赖**：严格遵循 `api → business → component → domain → framework`，组件间只经 interfaces 调用，不得跨层或反向依赖。
- **RESTful 命名**：URL 用小写 + 中划线、统一 `/api/` 前缀；HTTP 方法与增删改查一一对应。
- **Domain 层**：Entity 继承 `BaseEntity`，分页统一用 `PageQuery`/`PageResult`，复杂查询走 `extra/DO` + `extra/mapper`。
- **Service 层（business）**：BizService 编排层，调用 `domain` 与 `component`，方法只收发基础类型/Entity/DO/`Tuple`，禁止定义 DTO/VO。
- **组件层（component-*）**：每个组件封装一个业务领域；`interfaces` 全 `public`、`implementations` 强制 `package-private`，外部只能经 interfaces 访问，组件间单向依赖禁止循环（见 `java-component-layer` 规则）。
- **API 层日志**：所有 Controller 入口方法必须打印请求日志。
- **Early Return**：用卫语句提前返回，if-else 嵌套 ≤ 3 层。
- **复杂度红线**：文件 ≤300 行、方法 ≤50 行、参数 ≤5 个、嵌套 ≤3 层（Checkstyle 强制）。
- **前端 4 层架构**：`app / infra / service / ui` 分层，API 调用集中在 `service/`。
- **MD 文档命名**：AI 生成的 `.md` 统一为 `yyyyMMdd-HHmmss-{name}.md`，时间戳必须由 PowerShell 获取。

## 开发与验证流程

新增一个业务模块的标准顺序（均有对应 skill 可调用）：

1. **建表**：`create-table` 生成 SQL 到 `Documents/Sql变更/`。
2. **Domain**：`create-domain` 生成 Entity + Mapper。
3. **Service**：`create-service` 生成业务服务类。
4. **API**：`create-api` 生成 RestController。
5. **前端**：`create-web-page` 生成 CRUD 页面（Service + UI + 路由）。
6. **集成测试**：`create-service-it-test` / `create-api-it-test` 生成 IT，伴 `setup.sql`/`verify.sql`。
7. **本地验证**：启动前后端联调，并执行 `cd backend; mvn clean verify` 确保质量门通过。
8. **提交**：走 `git-commit-all` / `git-commit-session` 等标准提交流程，变更同走 CR。

## 质量保障（L2 机器强制层）

在 `backend/` 目录执行 `mvn clean verify` 触发完整质量门：

- **ArchUnit**：校验单向依赖链、包结构，以及禁止硬编码密钥等代码质量红线（`LayerDependencyTest` / `CodeQualityTest`）。
- **Checkstyle**：强制文件 ≤300 行、方法 ≤50 行、参数 ≤5 个、嵌套 ≤3 层、圈复杂度 ≤10、NPath 与命名规范。
- **JaCoCo**：业务代码行覆盖率 ≥85% 硬门禁（`check` 绑定 verify；已排除启动类/实体/表单/异常/分页/Mapper/框架工具等样板代码）。
- **GitHub Actions**：`.github/workflows/ci.yml` 在 push/PR 时自动执行后端 `mvn clean verify` 与前端 `tsc --noEmit` + `npm run build`。

## 禁止事项

以下为硬约束（均带原因，多数由 L2 质量门在 `mvn verify` 时强制拦截）：

- **禁止跨层/反向依赖**（如 `api` 直接访问 `domain`、`domain` 依赖上层）——破坏单向依赖链，ArchUnit `LayerDependencyTest` 会构建失败。
- **禁止硬编码密码/密钥/Token**——泄露风险，敏感配置必须走环境变量/配置中心，ArchUnit `CodeQualityTest` 强制校验。
- **禁止字符串拼接 SQL / 用 `${}` 拼接用户输入**——SQL 注入风险，必须用 MyBatis `#{}` 参数化查询。
- **禁止在日志中输出敏感信息**（密码/Token/身份证/手机号等）——信息泄露风险，需脱敏后再打印。
- **禁止超出复杂度红线**（文件>300 行、方法>50 行、参数>5 个、嵌套>3 层、圈复杂度>10）——降低可维护性，Checkstyle 会构建失败。
- **禁止业务代码行覆盖率低于 85%**——质量不达标，JaCoCo `check` 会构建失败。
- **禁止提交缺少版权头的代码文件**——违反统一版权规范。
- **禁止人工编写/猜测 MD 文档时间戳**——必须用 PowerShell `Get-Date` 获取，保证命名一致性。
- **禁止在命令中使用 `&&` 分隔**——本项目开发环境为 Windows PowerShell，不支持 `&&`，需用 `;`。

## AI 编排资产（L1 规范层）

`.qoder/` 目录提供随项目一同分发的 AI 能力：

- **rules/**：分层编码规范（Domain/Service/API/Web 各层、异常、日志、复杂度、安全等），随对话自动生效。
- **skills/**：可调用的生成与校验能力，如 `create-table`、`create-domain`、`create-service`、`create-api`、`create-web-page` 及对应的集成测试生成技能。
- **commands/**：标准操作指令，如 `start-server`、`start-web`、`start-all` 与 git 提交/合并流程。
- **agents/**：面向完整流程的子代理（如全栈 CRUD 模块生成、构建部署、集成测试编排）。
