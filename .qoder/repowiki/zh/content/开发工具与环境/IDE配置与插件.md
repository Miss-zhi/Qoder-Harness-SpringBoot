# IDE配置与插件

<cite>
**本文引用的文件**   
- [backend/pom.xml](file://backend/pom.xml)
- [backend/api/src/main/resources/application.yml](file://backend/api/src/main/resources/application.yml)
- [backend/config/checkstyle/checkstyle.xml](file://backend/config/checkstyle/checkstyle.xml)
- [web/package.json](file://web/package.json)
- [web/tsconfig.json](file://web/tsconfig.json)
- [web/vite.config.ts](file://web/vite.config.ts)
- [web/index.html](file://web/index.html)
- [README.md](file://README.md)
- [Harness-Engineering-开发指南.md](file://Harness-Engineering-开发指南.md)
</cite>

## 目录
1. [简介](#简介)
2. [项目结构](#项目结构)
3. [核心组件](#核心组件)
4. [架构总览](#架构总览)
5. [详细组件分析](#详细组件分析)
6. [依赖分析](#依赖分析)
7. [性能考虑](#性能考虑)
8. [故障排查指南](#故障排查指南)
9. [结论](#结论)
10. [附录](#附录)

## 简介
本文件面向使用 IntelliJ IDEA 与 VS Code 的开发者，提供针对本项目的 IDE 配置与插件推荐、代码格式化规则、Maven/前端构建集成、Spring Boot 与 React 调试、数据库连接调试以及常见问题的解决方案。目标是让团队快速搭建高效、一致的开发环境，减少“环境差异”带来的摩擦。

## 项目结构
本项目为前后端分离的全栈工程：
- 后端：基于 Spring Boot 3 + MyBatis，采用 Maven 多模块（api/business/domain/framework 等），并通过 Checkstyle/JaCoCo/ArchUnit 进行质量门禁。
- 前端：基于 React + TypeScript + Vite + Ant Design，通过 vite.config.ts 配置代理到后端服务端口。

```mermaid
graph TB
subgraph "后端"
A["backend/pom.xml"]
B["backend/api/src/main/resources/application.yml"]
C["backend/config/checkstyle/checkstyle.xml"]
end
subgraph "前端"
D["web/package.json"]
E["web/tsconfig.json"]
F["web/vite.config.ts"]
G["web/index.html"]
end
A --> B
A --> C
D --> E
D --> F
F --> G
```

图表来源
- [backend/pom.xml:1-130](file://backend/pom.xml#L1-L130)
- [backend/api/src/main/resources/application.yml:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)
- [backend/config/checkstyle/checkstyle.xml:1-169](file://backend/config/checkstyle/checkstyle.xml#L1-L169)
- [web/package.json:1-26](file://web/package.json#L1-L26)
- [web/tsconfig.json:1-20](file://web/tsconfig.json#L1-L20)
- [web/vite.config.ts:1-18](file://web/vite.config.ts#L1-L18)
- [web/index.html:1-15](file://web/index.html#L1-L15)

章节来源
- [README.md:1-178](file://README.md#L1-L178)
- [Harness-Engineering-开发指南.md:1-612](file://Harness-Engineering-开发指南.md#L1-L612)

## 核心组件
- 后端技术栈与构建
  - Java 17、Spring Boot 3.2.0、MyBatis 3.0.3、MySQL 8.0
  - Maven 聚合根在 backend/pom.xml，统一版本管理与插件（Checkstyle、JaCoCo、Failsafe）
  - application.yml 中通过环境变量注入数据库连接信息
- 前端技术栈与构建
  - React 18、TypeScript 5、Vite 5、Ant Design 5
  - tsconfig.json 启用严格模式与 JSX transform
  - vite.config.ts 配置开发服务器端口与 API 代理

章节来源
- [backend/pom.xml:1-130](file://backend/pom.xml#L1-L130)
- [backend/api/src/main/resources/application.yml:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)
- [web/package.json:1-26](file://web/package.json#L1-L26)
- [web/tsconfig.json:1-20](file://web/tsconfig.json#L1-L20)
- [web/vite.config.ts:1-18](file://web/vite.config.ts#L1-L18)

## 架构总览
下图展示 IDE 层与项目构建/运行时的交互关系，包括后端启动、前端开发与代理、数据库连接路径。

```mermaid
graph TB
IDE["IDE(IDEA / VS Code)"]
DevServer["前端开发服务器(Vite)"]
BackendApp["后端应用(Spring Boot)"]
DB["数据库(MySQL)"]
Lint["Checkstyle/ESLint/Prettier"]
Test["测试(JUnit/Mockito/Vitest)"]
IDE --> DevServer
IDE --> BackendApp
IDE --> Lint
IDE --> Test
DevServer --> |"代理 /api"| BackendApp
BackendApp --> |"JDBC"| DB
```

图表来源
- [web/vite.config.ts:1-18](file://web/vite.config.ts#L1-L18)
- [backend/api/src/main/resources/application.yml:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)
- [backend/pom.xml:1-130](file://backend/pom.xml#L1-L130)

## 详细组件分析

### IntelliJ IDEA 配置与插件推荐
- 基础设置
  - JDK 17 解释器与语言级别设置为 17
  - 编码统一为 UTF-8；行尾统一 LF
  - 自动导入优化，禁用多余 import
- 插件推荐
  - Lombok（若后续引入 Lombok）
  - MyBatis Plugin（增强 Mapper/XML 导航与 SQL 提示）
  - Maven Helper（加速依赖分析与构建）
  - Rainbow Brackets、Key Promoter X、Translation、GrepConsole（可选）
- Maven 集成
  - 在 IDEA 中导入 backend 作为 Maven 项目
  - 勾选“自动导入项目”“显示已执行但未使用的命令”
  - 在 Settings → Build → Maven 中指定本地 Maven 安装路径与用户 settings.xml
- Spring Boot 支持
  - 确保已安装 Spring Boot 插件（新版 IDEA 内置）
  - 在 Run/Debug Configurations 中添加 Spring Boot 启动项，指向 api 模块主类
  - 将 application.yml 中的环境变量以 VM options 或 Run Configuration 的环境变量方式注入
- 代码格式化与检查
  - 使用 Checkstyle 配置（backend/config/checkstyle/checkstyle.xml）
  - 在 IDEA 中安装 Checkstyle 插件并关联该配置文件
  - 建议开启“保存时自动运行 Checkstyle”
- 其他建议
  - 启用“Show .gitignore hints”“Enable Gradle/Java auto-import”
  - 调整 JVM 内存（如 -Xmx2g -XX:MaxMetaspaceSize=512m）

章节来源
- [backend/pom.xml:1-130](file://backend/pom.xml#L1-L130)
- [backend/config/checkstyle/checkstyle.xml:1-169](file://backend/config/checkstyle/checkstyle.xml#L1-L169)
- [backend/api/src/main/resources/application.yml:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)

### VS Code 推荐配置与扩展
- 必备扩展
  - Extension Pack for Java（Java 开发包）
  - Spring Boot Extension Pack（Spring Boot 支持）
  - ESLint、Prettier、EditorConfig for VS Code
  - GitLens、Markdown All in One
  - TypeScript and JavaScript Language Features（内置）
- 工作区设置（建议在项目根创建 .vscode/settings.json）
  - 设置默认格式化器为 Prettier，保存时自动格式化
  - 启用 EditorConfig 以统一缩进、换行、字符集
  - 配置 Java 编译与检查（如启用 Checkstyle 扩展）
  - 配置 TypeScript 编译选项与严格模式
- 任务与脚本
  - 使用 package.json 的 scripts（dev/build/preview）
  - 在 tasks.json 中封装常用命令（如 tsc --noEmit、npm run build）

章节来源
- [web/package.json:1-26](file://web/package.json#L1-L26)
- [web/tsconfig.json:1-20](file://web/tsconfig.json#L1-L20)

### 项目特定的 IDE 设置文件
- .editorconfig（建议添加于项目根）
  - 统一 charset、indent_style、indent_size、end_of_line、insert_final_newline
  - 针对不同文件类型设置不同缩进（如 TS/JS 2 空格，Java 4 空格）
- .vscode/settings.json（示例要点）
  - 默认格式化器、保存时格式化、ESLint 校验、Prettier 规则
  - 编辑器字体、字号、最小化渲染以提升性能
- .qoder 资产（如有）
  - 遵循 Harness Engineering 规范，保持 AI 规则与 Skill 一致性

章节来源
- [Harness-Engineering-开发指南.md:598-612](file://Harness-Engineering-开发指南.md#L598-L612)

### 调试环境配置
- 后端 Spring Boot 调试
  - 在 IDEA 中创建 Spring Boot 启动配置，选择 api 模块主类
  - 通过 application.yml 的环境变量注入数据库连接（DB_URL、DB_USERNAME、DB_PASSWORD）
  - 断点调试 Controller/Service/Mapper，查看请求参数与返回体
- 前端 React 调试
  - 使用 VS Code 的 Chrome/Edge 调试器，配合 @vitejs/plugin-react
  - 在 vite.config.ts 中确认 dev server 端口与代理配置
  - 在浏览器 Sources 面板设置断点，观察网络请求与状态
- 数据库连接调试
  - 在 IDEA Data Source 中新增 MySQL 数据源，使用 application.yml 中的 URL/用户名/密码
  - 验证连接后，可直接执行 SQL 与查看表结构
  - 若连接失败，优先检查环境变量与防火墙/时区设置

```mermaid
sequenceDiagram
participant Dev as "开发者"
participant IDE as "IDEA/VS Code"
participant FE as "Vite 前端"
participant BE as "Spring Boot 后端"
participant DB as "MySQL"
Dev->>IDE : 启动前端开发服务器
IDE-->>FE : npm run dev
Dev->>IDE : 启动后端调试
IDE-->>BE : java -jar / spring-boot : run
FE->>BE : 发起 /api/* 请求代理
BE->>DB : JDBC 查询/更新
DB-->>BE : 返回结果
BE-->>FE : JSON 响应
FE-->>Dev : 页面渲染/断点命中
```

图表来源
- [web/vite.config.ts:1-18](file://web/vite.config.ts#L1-L18)
- [backend/api/src/main/resources/application.yml:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)

章节来源
- [web/vite.config.ts:1-18](file://web/vite.config.ts#L1-L18)
- [backend/api/src/main/resources/application.yml:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)

### 代码格式化与质量规则
- 后端 Checkstyle
  - 规则涵盖文件行数、方法长度、参数数量、嵌套深度、圈复杂度、命名规范、空 catch、魔数等
  - 在 IDEA 中启用 Checkstyle 插件并关联配置文件
- 前端 ESLint + Prettier
  - 在 VS Code 中启用 ESLint 与 Prettier，保存时自动修复
  - 可结合 EditorConfig 统一缩进与换行
- 提交前检查
  - 建议使用 pre-commit 钩子（husky + lint-staged）在前端执行 ESLint/Prettier
  - 后端可通过 mvn verify 触发 Checkstyle 与单元测试

章节来源
- [backend/config/checkstyle/checkstyle.xml:1-169](file://backend/config/checkstyle/checkstyle.xml#L1-L169)
- [web/package.json:1-26](file://web/package.json#L1-L26)

### 常见问题与解决方案
- 后端无法连接数据库
  - 检查 application.yml 中 DB_URL、DB_USERNAME、DB_PASSWORD 是否通过环境变量正确注入
  - 确认 MySQL 服务可用、端口可达、时区与 SSL 参数正确
- 前端代理无效
  - 确认 vite.config.ts 中 server.proxy 配置目标地址与 changeOrigin
  - 检查浏览器控制台 Network 中请求是否被代理到后端
- Checkstyle 报错
  - 根据错误提示修复代码风格问题（命名、复杂度、空 catch 等）
  - 在 IDEA 中打开 Checkstyle 报告定位具体位置
- 前端类型检查失败
  - 使用 tsc --noEmit 检查类型错误，修复 tsconfig.json 或源码
- 性能卡顿
  - 增大 IDEA 堆内存，关闭不必要的插件
  - 前端关闭实时预览与高亮，启用最小化渲染

章节来源
- [backend/api/src/main/resources/application.yml:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)
- [web/vite.config.ts:1-18](file://web/vite.config.ts#L1-L18)
- [backend/config/checkstyle/checkstyle.xml:1-169](file://backend/config/checkstyle/checkstyle.xml#L1-L169)

## 依赖分析
- 后端依赖管理集中在 backend/pom.xml，统一 Spring Boot、MyBatis、MySQL Connector 版本
- 前端依赖在 web/package.json，包含 React、Ant Design、Axios 及 Vite/TS 工具链
- 质量工具：Checkstyle、JaCoCo、ArchUnit（后端）；ESLint/Prettier（前端，建议补充）

```mermaid
graph LR
POM["backend/pom.xml"]
APPYML["application.yml"]
CHECKSTYLE["checkstyle.xml"]
PKG["web/package.json"]
TSCONFIG["tsconfig.json"]
VITE["vite.config.ts"]
POM --> APPYML
POM --> CHECKSTYLE
PKG --> TSCONFIG
PKG --> VITE
```

图表来源
- [backend/pom.xml:1-130](file://backend/pom.xml#L1-L130)
- [backend/api/src/main/resources/application.yml:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)
- [backend/config/checkstyle/checkstyle.xml:1-169](file://backend/config/checkstyle/checkstyle.xml#L1-L169)
- [web/package.json:1-26](file://web/package.json#L1-L26)
- [web/tsconfig.json:1-20](file://web/tsconfig.json#L1-L20)
- [web/vite.config.ts:1-18](file://web/vite.config.ts#L1-L18)

章节来源
- [backend/pom.xml:1-130](file://backend/pom.xml#L1-L130)
- [web/package.json:1-26](file://web/package.json#L1-L26)

## 性能考虑
- IDEA 性能
  - 增加堆内存（-Xmx2g）、排除不必要索引目录
  - 禁用不常用插件，开启“Power Save Mode”仅在必要时
- 前端性能
  - 使用 Vite 热更新，避免全量刷新
  - 合理拆分路由与组件，按需加载
- 构建与检查
  - 增量编译与并行构建（Maven -T）
  - 仅对变更文件执行 ESLint/Prettier（lint-staged）

[本节为通用指导，无需特定文件引用]

## 故障排查指南
- 启动失败
  - 后端：检查端口占用、环境变量、依赖下载完整性
  - 前端：清理 node_modules 与缓存，重新安装依赖
- 调试无断点
  - 确认源码与编译产物一致，未混淆
  - 前端启用 source map
- 数据库连接异常
  - 检查驱动版本与 URL 参数（SSL、时区）
  - 使用 IDEA Data Source 验证连接

章节来源
- [backend/api/src/main/resources/application.yml:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)
- [web/vite.config.ts:1-18](file://web/vite.config.ts#L1-L18)

## 结论
通过统一的 IDE 配置、插件生态与质量规则，团队可在 IntelliJ IDEA 与 VS Code 中获得一致的编码体验。结合后端 Checkstyle/JaCoCo 与前端 ESLint/Prettier，以及 Vite/Spring Boot 的调试能力，能够快速定位问题、提升效率。建议持续完善 .editorconfig 与 .vscode/settings.json，使团队规范落地到每个开发者机器。

[本节为总结性内容，无需特定文件引用]

## 附录
- 快速命令参考
  - 后端：mvn clean verify（在 backend 目录下执行）
  - 前端：npm install && npm run dev（在 web 目录下执行）
- 相关文档
  - README.md：项目定位、结构与质量门说明
  - Harness-Engineering-开发指南.md：全流程与最佳实践

章节来源
- [README.md:1-178](file://README.md#L1-L178)
- [Harness-Engineering-开发指南.md:1-612](file://Harness-Engineering-开发指南.md#L1-L612)