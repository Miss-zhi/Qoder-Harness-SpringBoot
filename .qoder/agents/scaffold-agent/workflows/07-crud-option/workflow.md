# 工作流 7：追加 CRUD 模块和测试（可选）

## 目标
在已搭建的脚手架工程中，按需切换到 develop-agent 添加业务模块，或切换到 integration-test-agent 生成集成测试，或直接调用测试 Skill 生成测试用例。

## 前置条件
前 6 个工作流全部完成，工程已可编译运行。

## 使用方式

### A. 追加 CRUD 业务模块

1. 询问用户需要创建的业务实体名称（如 `Customer`）
2. 提示用户使用 develop-agent（.qoder 资产已在工作流 6 中自动复制）：

> **切换到 develop-agent：**
> ```
> /develop-agent
> ```
> develop-agent 会在当前工程中自动执行：
> 1. create-table → 生成建表 SQL
> 2. create-domain → 生成 Entity + Mapper
> 3. create-service → 生成 Service 层
> 4. create-api → 生成 Controller + Form
> 5. create-web-page → 生成前端页面 + 路由

### B. 生成集成测试

在 CRUD 模块创建完成后，可按需为已有 Service 或 Controller 生成集成测试：

#### 方式 1：通过 integration-test-agent 编排（推荐）

> **切换到 integration-test-agent：**
> ```
> /integration-test-agent
> ```
> 输入指令示例：
> - `为 XxxService 生成所有测试` → 生成 Service 层集成测试
> - `为 XxxController 生成所有测试` → 生成 API 层集成测试
> - `为 XxxService 的 create 方法生成测试` → 仅生成指定方法的测试

#### 方式 2：直接调用测试 Skill

| Skill | 用途 | 说明 |
|-------|------|------|
| `create-service-it-test` | Service 层集成测试 | 为 business-test 模块生成 IT 类 + setup.sql/verify.sql |
| `create-api-it-test` | API 层集成测试 | 为 backend-test 模块生成 IT 类 + setup.sql/verify.sql |
| `mock-db-data` | 构造测试数据 | 对测试数据库执行 INSERT/UPDATE/DELETE（按 create_by 隔离） |
| `query-db` | 查询测试数据 | 测试数据库只读查询 |

### C. 代码审查

| Skill | 用途 |
|-------|------|
| `review-web` | 审查前端代码的分层依赖、TypeScript 类型安全和命名规范 |

## 已包含的测试基础设施

脚手架已在以下工作流中预置了测试支持：
- **01-create-directories**：创建 `business-test` / `backend-test` / `component-test` 目录
- **02-backend-configs**：生成 `business-test/pom.xml` / `backend-test/pom.xml`，父 pom 聚合 failsafe-plugin
- **03-java-infrastructure**：生成 `AbstractBusinessIT.java` + `business-test` application.yml

## 可用测试规则

| 规则文件 | 作用 |
|---------|------|
| `.qoder/rules/it-test-common.mdc` | IT 测试通用合规：目录结构、setup.sql/verify.sql 格式 |
| `.qoder/rules/it-api-test-validate.mdc` | API IT 专属校验：包名、基类、断言 |
| `.qoder/rules/it-service-test-validate.mdc` | Service IT 专属校验：包名、基类、方法签名 |
| `.qoder/rules/java-service-test-layer.mdc` | Service 测试层规范：setup.sql/verify.sql 数据管理 |

## 注意事项
- scaffold-agent 本身不调用 develop-agent 或 integration-test-agent，仅告知用户如何切换
- develop-agent 和 integration-test-agent 依赖 `.qoder/rules/` 中的规范文件，已在工作流 6 中自动复制到目标工程
