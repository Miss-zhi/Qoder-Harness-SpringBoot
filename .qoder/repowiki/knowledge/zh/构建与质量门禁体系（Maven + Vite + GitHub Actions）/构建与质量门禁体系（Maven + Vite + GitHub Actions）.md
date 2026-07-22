---
kind: build_system
name: 构建与质量门禁体系（Maven + Vite + GitHub Actions）
category: build_system
scope:
    - '**'
source_files:
    - backend/pom.xml
    - backend/config/checkstyle/checkstyle.xml
    - .github/workflows/ci.yml
    - web/package.json
    - web/vite.config.ts
---

本仓库采用前后端分离的双栈构建方案：后端基于 Maven 多模块聚合工程，前端基于 Vite + TypeScript SPA；通过 GitHub Actions 在 CI 中串联编译、静态检查、架构测试与覆盖率报告，形成 L2 机器强制质量门。

## 1. 构建系统概览
- 后端：Spring Boot 3.2 + MyBatis，Maven 聚合根 backend/pom.xml 管理 api / business / domain / framework / business-test / backend-test 六个子模块，统一声明 Java 17、依赖版本与插件行为。
- 前端：Vite 5 + React 18 + Ant Design 5，web/package.json 提供 dev/build/preview 脚本，TypeScript 严格类型检查作为构建前置步骤。
- CI：.github/workflows/ci.yml 定义两个并行 job：backend-quality（JDK 17 + Maven verify）与 frontend-check（Node 20 + tsc --noEmit + npm run build）。

## 2. 关键文件与职责
- backend/pom.xml：聚合根，集中声明 Spring Boot parent、MyBatis/MySQL 版本、ArchUnit/Checkstyle/JaCoCo 版本，并通过 dependencyManagement 锁定内部模块版本；在 build/plugins 中绑定 Failsafe（IT）、Checkstyle（verify 阶段 failOnError）、JaCoCo（prepare-agent + report）。
- backend/config/checkstyle/checkstyle.xml：团队级 Checkstyle 规则集，包含文件长度≤300、方法长度≤50、参数≤5、嵌套≤3层、禁止 System.out/printStackTrace、TODO/FIXME 警告、未使用 import、通配符 import、空 catch、Magic Number 等，每条规则附带中文提示便于 Agent 自动修复。
- .github/workflows/ci.yml：触发条件为 push main/develop 与 PR on main；backend 工作目录设为 backend，执行 mvn -B clean verify 一次性跑完 compile → test（含 ArchUnit）→ checkstyle → jacoco report，并将 JaCoCo HTML 报告上传为 artifact；frontend 在 web 目录下安装依赖后执行 npx tsc --noEmit 和 npm run build。
- web/vite.config.ts：开发服务器端口 3000，配置 /api 反向代理到 http://localhost:8080，使前端本地联调直接命中后端 API。
- web/package.json：定义 dev/build/preview 脚本，其中 build 先执行 tsc 再做 vite build，确保类型错误阻断构建。

## 3. 架构与约定
- 分层依赖方向：api → business → domain → framework，由 ArchUnit 在 backend/backend-test 中验证，违反时 CI 失败。
- 质量门策略：Checkstyle 与 ArchUnit 为硬门禁（failOnError/failOnViolation），JaCoCo 当前仅生成报告不卡流水线，注释指明后续可升级为 LINE≥80% 的硬门槛。
- 集成测试隔离：Failsafe 插件将 *IT.java 从单元测试中剥离，独立生命周期 integration-test + verify，避免污染普通测试速度。
- 跨模块共享配置：Checkstyle XML 放在 backend/config/checkstyle/，通过 session.executionRootDirectory 绝对路径引用，保证所有子模块共用同一份规则。

## 4. 开发者应遵循的规则
- 在 backend/ 目录下执行 Maven 命令，确保 session.executionRootDirectory 指向聚合根，否则 Checkstyle 找不到配置文件。
- 新增业务类需遵守 Checkstyle 限制（单文件≤300行、单方法≤50行、参数≤5、嵌套≤3层），并移除 TODO/FIXME 标记后再提交。
- 集成测试类命名以 *IT.java 结尾，放入对应模块的 src/test/java，由 Failsafe 自动发现。
- 前端修改后运行 npm run build 或让 CI 的 tsc --noEmit 捕获类型错误；本地联调通过 Vite 代理访问后端 /api。
- 若需提升覆盖率门槛，在 backend/pom.xml 的 JaCoCo report 执行目标上添加 check 目标并设置阈值。