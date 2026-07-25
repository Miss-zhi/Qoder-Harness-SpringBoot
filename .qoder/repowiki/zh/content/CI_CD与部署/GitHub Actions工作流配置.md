# GitHub Actions工作流配置

<cite>
**本文引用的文件**   
- [ci.yml](file://.github/workflows/ci.yml)
- [pom.xml（聚合根）](file://backend/pom.xml)
- [application.yml（后端主配置）](file://backend/api/src/main/resources/application.yml)
- [application.yml（业务测试配置）](file://backend/business-test/src/test/resources/application.yml)
- [package.json（前端脚本与依赖）](file://web/package.json)
- [tsconfig.json（TypeScript 编译选项）](file://web/tsconfig.json)
- [vite.config.ts（Vite 构建与代理）](file://web/vite.config.ts)
- [checkstyle.xml（代码风格规则）](file://backend/config/checkstyle/checkstyle.xml)
</cite>

## 目录
1. [简介](#简介)
2. [项目结构](#项目结构)
3. [核心组件](#核心组件)
4. [架构总览](#架构总览)
5. [详细组件分析](#详细组件分析)
6. [依赖关系分析](#依赖关系分析)
7. [性能考量](#性能考量)
8. [故障排除指南](#故障排除指南)
9. [结论](#结论)
10. [附录](#附录)

## 简介
本文件面向使用 GitHub Actions 的 CI/CD 流水线，系统化说明触发条件、执行环境、作业编排以及前后端质量检查流程。重点覆盖：
- 后端质量门禁：JDK 17、MySQL 服务、Maven 构建、Checkstyle、ArchUnit、JaCoCo 覆盖率与集成测试
- 前端质量门禁：Node.js 20、依赖安装、TypeScript 类型检查与 Vite 构建
- 环境变量与服务依赖管理策略
- 缓存优化与可观测性（制品上传）
- 自定义工作流开发指南与常见问题排查

## 项目结构
仓库采用前后端分离的多模块工程组织：
- 后端为 Spring Boot + MyBatis + Maven 多模块，包含 api、business、framework、domain、business-test、backend-test、coverage 等模块
- 前端基于 React + TypeScript + Vite，通过 npm scripts 驱动构建与类型检查
- CI 定义在 .github/workflows/ci.yml，统一编排两个并行作业：backend-quality 与 frontend-check

```mermaid
graph TB
subgraph "CI 入口"
A[".github/workflows/ci.yml"]
end
subgraph "后端"
B["backend/pom.xml"]
C["backend/api/src/main/resources/application.yml"]
D["backend/business-test/src/test/resources/application.yml"]
E["backend/config/checkstyle/checkstyle.xml"]
end
subgraph "前端"
F["web/package.json"]
G["web/tsconfig.json"]
H["web/vite.config.ts"]
end
A --> B
A --> F
B --> C
B --> D
B --> E
F --> G
F --> H
```

图表来源
- [ci.yml:1-81](file://.github/workflows/ci.yml#L1-L81)
- [pom.xml（聚合根）:1-130](file://backend/pom.xml#L1-L130)
- [application.yml（后端主配置）:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)
- [application.yml（业务测试配置）:1-12](file://backend/business-test/src/test/resources/application.yml#L1-L12)
- [checkstyle.xml（代码风格规则）:1-169](file://backend/config/checkstyle/checkstyle.xml#L1-L169)
- [package.json（前端脚本与依赖）:1-26](file://web/package.json#L1-L26)
- [tsconfig.json（TypeScript 编译选项）:1-20](file://web/tsconfig.json#L1-L20)
- [vite.config.ts（Vite 构建与代理）:1-18](file://web/vite.config.ts#L1-L18)

章节来源
- [ci.yml:1-81](file://.github/workflows/ci.yml#L1-L81)

## 核心组件
- 触发条件
  - push 到 main、develop 分支时触发
  - pull_request 目标分支为 main 时触发
- 作业编排
  - backend-quality：运行在 ubuntu-latest，启动 MySQL 8.0 服务，设置 JDK 17，执行 Maven verify（含 Checkstyle、ArchUnit、集成测试、JaCoCo），并上传覆盖率报告
  - frontend-check：运行在 ubuntu-latest，设置 Node.js 20，安装依赖，执行 TypeScript 类型检查与构建
- 环境变量
  - DB_URL、DB_USERNAME、DB_PASSWORD 注入给后端应用与测试
- 缓存
  - Maven 依赖缓存启用，加速构建

章节来源
- [ci.yml:11-15](file://.github/workflows/ci.yml#L11-L15)
- [ci.yml:18-61](file://.github/workflows/ci.yml#L18-L61)
- [ci.yml:62-81](file://.github/workflows/ci.yml#L62-L81)

## 架构总览
下图展示 CI 作业与外部服务的交互关系，包括 GitHub Actions Runner、MySQL 服务容器、Maven 构建与前端构建。

```mermaid
sequenceDiagram
participant GH as "GitHub 事件"
participant Runner as "Actions Runner"
participant Backend as "backend-quality 作业"
participant MySQL as "MySQL 8.0 服务"
participant Frontend as "frontend-check 作业"
GH->>Runner : 触发 push / PR
Runner->>Backend : 启动作业
Backend->>MySQL : 启动服务并健康检查
Backend->>Backend : setup-java(JDK17)+maven cache
Backend->>Backend : mvn clean verify<br/>Checkstyle/ArchUnit/IT/JaCoCo
Backend-->>Runner : 上传 JaCoCo 报告
Runner->>Frontend : 启动作业
Frontend->>Frontend : setup-node(Node20)+npm install
Frontend->>Frontend : tsc --noEmit
Frontend->>Frontend : npm run build
```

图表来源
- [ci.yml:18-81](file://.github/workflows/ci.yml#L18-L81)

## 详细组件分析

### 后端质量检查流程（backend-quality）
- 执行环境
  - 操作系统：ubuntu-latest
  - JDK：Temurin 17（actions/setup-java@v4）
  - 工作目录：backend（defaults.run.working-directory）
- 服务依赖
  - MySQL 8.0 容器，端口映射 3306，健康检查命令确保就绪
  - 环境变量：DB_URL、DB_USERNAME、DB_PASSWORD
- 构建与验证
  - 命令：mvn -B clean verify
  - 阶段与插件
    - maven-failsafe-plugin：执行 *IT.java 集成测试
    - maven-checkstyle-plugin：绑定 verify 阶段，强制失败
    - jacoco-maven-plugin：prepare-agent 采集覆盖率，report 生成报告
  - 产物上传：always() 条件下上传 jacoco 报告至 artifacts
- 关键配置要点
  - checkstyle 配置文件路径指向聚合根下的 config/checkstyle/checkstyle.xml
  - ArchUnit 规则允许“无匹配类”不失败，便于脚手架初始化阶段平滑演进
  - 数据库连接参数通过环境变量注入，默认值与本地一致

```mermaid
flowchart TD
Start(["开始"]) --> Checkout["检出代码"]
Checkout --> SetupJDK["设置 JDK 17 + 缓存"]
SetupJDK --> RunVerify["执行 mvn clean verify"]
RunVerify --> Checkstyle{"Checkstyle 通过?"}
Checkstyle --> |否| Fail["失败并终止"]
Checkstyle --> |是| ArchUnit["ArchUnit 规则校验"]
ArchUnit --> ITTest{"集成测试通过?"}
ITTest --> |否| Fail
ITTest --> |是| JaCoCo["JaCoCo 覆盖率采集与报告"]
JaCoCo --> Upload["上传覆盖率报告"]
Upload --> End(["结束"])
Fail --> End
```

图表来源
- [ci.yml:18-61](file://.github/workflows/ci.yml#L18-L61)
- [pom.xml（聚合根）:68-129](file://backend/pom.xml#L68-L129)
- [checkstyle.xml（代码风格规则）:1-169](file://backend/config/checkstyle/checkstyle.xml#L1-L169)

章节来源
- [ci.yml:18-61](file://.github/workflows/ci.yml#L18-L61)
- [pom.xml（聚合根）:68-129](file://backend/pom.xml#L68-L129)
- [application.yml（后端主配置）:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)
- [application.yml（业务测试配置）:1-12](file://backend/business-test/src/test/resources/application.yml#L1-L12)
- [archunit.properties:1-5](file://backend/backend-test/src/test/resources/archunit.properties#L1-L5)

### 前端代码检查流程（frontend-check）
- 执行环境
  - 操作系统：ubuntu-latest
  - Node.js：20（actions/setup-node@v4）
  - 工作目录：web（defaults.run.working-directory）
- 步骤
  - 安装依赖：npm install
  - 类型检查：npx tsc --noEmit
  - 构建：npm run build（tsc && vite build）
- 构建与代理
  - Vite 开发服务器端口 3000，/api 代理到 http://localhost:8080
- 类型检查配置
  - tsconfig.json 开启 strict、ES2020 target、bundler 模块解析、React JSX 支持

```mermaid
flowchart TD
StartFE(["开始"]) --> CheckoutFE["检出代码"]
CheckoutFE --> SetupNode["设置 Node.js 20"]
SetupNode --> InstallDeps["npm install"]
InstallDeps --> TypeCheck["tsc --noEmit"]
TypeCheck --> Build["npm run build (tsc && vite build)"]
Build --> EndFE(["结束"])
```

图表来源
- [ci.yml:62-81](file://.github/workflows/ci.yml#L62-L81)
- [package.json（前端脚本与依赖）:1-26](file://web/package.json#L1-L26)
- [tsconfig.json（TypeScript 编译选项）:1-20](file://web/tsconfig.json#L1-L20)
- [vite.config.ts（Vite 构建与代理）:1-18](file://web/vite.config.ts#L1-L18)

章节来源
- [ci.yml:62-81](file://.github/workflows/ci.yml#L62-L81)
- [package.json（前端脚本与依赖）:1-26](file://web/package.json#L1-L26)
- [tsconfig.json（TypeScript 编译选项）:1-20](file://web/tsconfig.json#L1-L20)
- [vite.config.ts（Vite 构建与代理）:1-18](file://web/vite.config.ts#L1-L18)

### 环境变量与服务依赖管理
- 环境变量
  - DB_URL、DB_USERNAME、DB_PASSWORD 由 CI 作业注入，供 application.yml 读取
  - 应用层默认值与 CI 保持一致，保证本地与 CI 行为一致
- 服务依赖
  - MySQL 作为 service 启动，健康检查确保就绪后再执行构建
  - 端口映射 3306，供进程内访问 localhost:3306
- 最佳实践
  - 敏感信息通过 CI 变量或 Secrets 管理，避免硬编码
  - 将数据库相关配置集中到 application.yml，并通过环境变量覆盖

章节来源
- [ci.yml:21-39](file://.github/workflows/ci.yml#L21-L39)
- [application.yml（后端主配置）:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)
- [application.yml（业务测试配置）:1-12](file://backend/business-test/src/test/resources/application.yml#L1-L12)

### 缓存优化策略
- Maven 依赖缓存
  - actions/setup-java@v4 中启用 cache: maven，自动缓存 ~/.m2/repository，显著缩短后续构建时间
- 前端依赖缓存
  - 当前未显式启用 node_modules 缓存；建议结合 actions/cache 缓存 package-lock.json 以加速安装
- 制品缓存
  - 覆盖率报告通过 actions/upload-artifact@v4 持久化，便于下载与分析

章节来源
- [ci.yml:43-48](file://.github/workflows/ci.yml#L43-L48)
- [ci.yml:55-61](file://.github/workflows/ci.yml#L55-L61)

## 依赖关系分析
- 作业级依赖
  - backend-quality 依赖 MySQL 服务容器
  - frontend-check 仅依赖 Node.js 环境与 npm 包
- 模块级依赖
  - 后端聚合根 pom.xml 声明子模块与插件生命周期绑定
  - Checkstyle、JaCoCo、Failsafe 均绑定 verify 阶段，形成统一质量门禁
- 运行时依赖
  - 应用通过 application.yml 读取数据库连接参数
  - 前端通过 vite.config.ts 配置开发代理

```mermaid
graph LR
CI[".github/workflows/ci.yml"] --> BE["backend/pom.xml"]
CI --> FE["web/package.json"]
BE --> CS["backend/config/checkstyle/checkstyle.xml"]
BE --> APPYML["backend/api/src/main/resources/application.yml"]
BE --> TESTYML["backend/business-test/src/test/resources/application.yml"]
FE --> TSCFG["web/tsconfig.json"]
FE --> VITECFG["web/vite.config.ts"]
```

图表来源
- [ci.yml:1-81](file://.github/workflows/ci.yml#L1-L81)
- [pom.xml（聚合根）:1-130](file://backend/pom.xml#L1-L130)
- [checkstyle.xml（代码风格规则）:1-169](file://backend/config/checkstyle/checkstyle.xml#L1-L169)
- [application.yml（后端主配置）:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)
- [application.yml（业务测试配置）:1-12](file://backend/business-test/src/test/resources/application.yml#L1-L12)
- [package.json（前端脚本与依赖）:1-26](file://web/package.json#L1-L26)
- [tsconfig.json（TypeScript 编译选项）:1-20](file://web/tsconfig.json#L1-L20)
- [vite.config.ts（Vite 构建与代理）:1-18](file://web/vite.config.ts#L1-L18)

章节来源
- [pom.xml（聚合根）:68-129](file://backend/pom.xml#L68-L129)
- [ci.yml:18-81](file://.github/workflows/ci.yml#L18-L81)

## 性能考量
- 并行作业
  - backend-quality 与 frontend-check 并行执行，缩短整体流水线时长
- 缓存命中
  - Maven 依赖缓存有效减少下载时间；建议为前端也启用依赖缓存
- 资源选择
  - ubuntu-latest 提供充足 CPU/内存，适合并发构建与测试
- 构建优化建议
  - 对前端启用 actions/cache 缓存 node_modules
  - 在后端引入增量构建（如跳过无关模块）与并行测试（按模块拆分）

[本节为通用指导，不直接分析具体文件]

## 故障排除指南
- MySQL 服务无法就绪
  - 检查 health-cmd 与端口映射是否正确
  - 确认环境变量 MYSQL_ROOT_PASSWORD、MYSQL_DATABASE 是否设置
  - 查看 Runner 日志中的服务启动输出
- 数据库连接失败
  - 核对 DB_URL、DB_USERNAME、DB_PASSWORD 是否与 application.yml 默认值一致
  - 确认 MySQL 服务端口 3306 未被占用
- Checkstyle 失败
  - 根据错误提示修复命名、复杂度、空 catch、魔数等问题
  - 必要时调整 checkstyle.xml 规则阈值
- ArchUnit 失败
  - 检查 archunit.properties 中 failOnEmptyShould 配置是否符合预期
  - 确认包结构与分层依赖符合规则
- 集成测试失败
  - 检查 Failsafe 插件是否包含 *IT.java
  - 确认数据库 schema 与数据准备正确
- 前端类型检查失败
  - 根据 tsc 报错修复类型问题
  - 检查 tsconfig.json 的 strict、moduleResolution、jsx 等选项
- 构建失败
  - 前端：确认 npm install 成功且依赖版本兼容
  - 后端：清理缓存后重试 mvn clean verify

章节来源
- [ci.yml:21-39](file://.github/workflows/ci.yml#L21-L39)
- [application.yml（后端主配置）:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)
- [pom.xml（聚合根）:68-129](file://backend/pom.xml#L68-L129)
- [checkstyle.xml（代码风格规则）:1-169](file://backend/config/checkstyle/checkstyle.xml#L1-L169)
- [archunit.properties:1-5](file://backend/backend-test/src/test/resources/archunit.properties#L1-L5)
- [tsconfig.json（TypeScript 编译选项）:1-20](file://web/tsconfig.json#L1-L20)
- [package.json（前端脚本与依赖）:1-26](file://web/package.json#L1-L26)

## 结论
本工作流通过并行作业与标准化质量门禁，确保前后端代码在提交与合并前达到一致的质量标准。后端借助 Checkstyle、ArchUnit、JaCoCo 与集成测试形成闭环；前端通过 TypeScript 类型检查与 Vite 构建保障稳定性。合理的环境变量与服务依赖管理、缓存策略与制品上传，使流水线具备高可用性与可观测性。建议在现有基础上进一步完善前端依赖缓存与更细粒度的测试隔离，以提升构建效率与可维护性。

[本节为总结性内容，不直接分析具体文件]

## 附录
- 自定义工作流开发指南
  - 新增触发条件：在 on.push.branches 或 on.pull_request.branches 中添加分支名
  - 新增作业：在 jobs 下定义新作业，指定 runs-on、steps、env、services
  - 复用公共步骤：通过 reusable workflows 或 composite actions 抽象常用逻辑
  - 环境变量管理：优先使用 GitHub Secrets，避免在仓库中暴露敏感信息
  - 缓存策略：为 Maven 与 Node 依赖分别启用缓存，提升构建速度
- 常见命令参考
  - 后端：mvn -B clean verify
  - 前端：npx tsc --noEmit；npm run build
- 监控与诊断
  - 利用 actions/upload-artifact 上传覆盖率与构建产物
  - 在关键步骤添加日志输出，便于定位问题

[本节为通用指导，不直接分析具体文件]