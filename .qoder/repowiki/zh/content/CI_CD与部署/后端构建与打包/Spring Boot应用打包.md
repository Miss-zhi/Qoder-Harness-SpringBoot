# Spring Boot应用打包

<cite>
**本文引用的文件**   
- [backend/pom.xml](file://backend/pom.xml)
- [backend/api/pom.xml](file://backend/api/pom.xml)
- [backend/business/pom.xml](file://backend/business/pom.xml)
- [backend/domain/pom.xml](file://backend/domain/pom.xml)
- [backend/framework/pom.xml](file://backend/framework/pom.xml)
- [backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java)
- [backend/api/src/main/resources/application.yml](file://backend/api/src/main/resources/application.yml)
- [backend/business-test/src/test/resources/application.yml](file://backend/business-test/src/test/resources/application.yml)
- [.github/workflows/ci.yml](file://.github/workflows/ci.yml)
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
本文件面向Spring Boot应用的打包与发布，围绕Maven多模块工程中的spring-boot-maven-plugin配置、JAR可执行包生成、资源处理与过滤、配置文件组织与环境分离、主启动类与自动装配机制、以及生产环境最佳实践进行系统化说明。文档同时结合当前仓库的实际POM与配置文件，给出可操作的打包流程与优化建议。

## 项目结构
后端采用Maven多模块聚合工程：
- 根模块负责统一版本管理、插件编排与质量门禁（Checkstyle、JaCoCo、Failsafe）。
- api模块为Web入口，包含Spring Boot主类与Web依赖，并配置spring-boot-maven-plugin以生成可执行JAR。
- business、domain、framework为业务与基础能力模块，按职责拆分，最终由api模块聚合运行。

```mermaid
graph TB
subgraph "后端聚合工程"
ROOT["根模块<br/>scaffold-backend"]
API["API模块<br/>scaffold-api"]
BUS["业务模块<br/>scaffold-business"]
DOM["领域模块<br/>scaffold-domain"]
FW["框架模块<br/>scaffold-framework"]
end
ROOT --> API
ROOT --> BUS
ROOT --> DOM
ROOT --> FW
API --> BUS
API --> FW
BUS --> DOM
BUS --> FW
DOM --> FW
```

**图表来源** 
- [backend/pom.xml:21-29](file://backend/pom.xml#L21-L29)

**章节来源**
- [backend/pom.xml:1-30](file://backend/pom.xml#L1-L30)

## 核心组件
- Spring Boot Maven插件：在api模块中声明mainClass，用于生成可执行JAR并内嵌Tomcat。
- 主启动类：ScaffoldApplication使用@SpringBootApplication、@ComponentScan、@MapperScan完成组件扫描与MyBatis Mapper发现。
- 配置文件：application.yml通过环境变量注入数据库连接信息，便于不同环境切换。
- CI流水线：GitHub Actions执行clean verify，触发Checkstyle、JaCoCo、集成测试等质量门禁。

**章节来源**
- [backend/api/pom.xml:18-28](file://backend/api/pom.xml#L18-L28)
- [backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java:11-18](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java#L11-L18)
- [backend/api/src/main/resources/application.yml:3-15](file://backend/api/src/main/resources/application.yml#L3-L15)
- [.github/workflows/ci.yml:50-53](file://.github/workflows/ci.yml#L50-L53)

## 架构总览
下图展示从Maven构建到Spring Boot应用启动的关键路径：Maven解析POM与依赖，spring-boot-maven-plugin打包并生成可执行JAR；运行时由ScaffoldApplication.main触发Spring容器初始化，加载application.yml并完成数据源与MyBatis装配。

```mermaid
sequenceDiagram
participant Dev as "开发者/CI"
participant Maven as "Maven构建"
participant Plugin as "spring-boot-maven-plugin"
participant JAR as "可执行JAR"
participant App as "ScaffoldApplication"
participant Spring as "Spring容器"
participant DB as "MySQL"
Dev->>Maven : mvn clean verify
Maven->>Plugin : 解析POM并执行打包
Plugin-->>JAR : 生成可执行JAR(含依赖与资源)
Dev->>JAR : java -jar xxx.jar
JAR->>App : 调用main()
App->>Spring : 启动上下文并自动装配
Spring->>DB : 根据application.yml建立连接
Spring-->>Dev : 服务就绪
```

**图表来源** 
- [backend/api/pom.xml:18-28](file://backend/api/pom.xml#L18-L28)
- [backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java:11-18](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java#L11-L18)
- [backend/api/src/main/resources/application.yml:3-15](file://backend/api/src/main/resources/application.yml#L3-L15)

## 详细组件分析

### Spring Boot Maven插件与可执行JAR
- 插件位置：api模块的build.plugins中声明spring-boot-maven-plugin，并设置mainClass指向ScaffoldApplication。
- 打包产物：默认生成可执行JAR，内嵌依赖与Spring Boot引导类，可直接java -jar运行。
- 扩展点：如需自定义布局或排除依赖，可在该插件configuration中进一步配置（当前仓库未启用额外参数）。

```mermaid
flowchart TD
Start(["进入api模块构建"]) --> ReadPOM["读取pom.xml<br/>定位spring-boot-maven-plugin"]
ReadPOM --> ResolveDeps["解析依赖树"]
ResolveDeps --> Package["打包classes与resources"]
Package --> Manifest["写入MANIFEST.MF<br/>指定Main-Class"]
Manifest --> Jar["生成可执行JAR"]
Jar --> End(["构建完成"])
```

**图表来源** 
- [backend/api/pom.xml:18-28](file://backend/api/pom.xml#L18-L28)

**章节来源**
- [backend/api/pom.xml:18-28](file://backend/api/pom.xml#L18-L28)

### 主启动类与自动装配
- ScaffoldApplication使用@SpringBootApplication开启自动装配与组件扫描。
- @ComponentScan显式指定扫描范围，覆盖api、business、domain三个包，确保Controller、Service、Entity、Mapper等能被正确发现。
- @MapperScan指定MyBatis Mapper接口所在包，简化Mapper注册。
- main方法通过SpringApplication.run启动应用。

```mermaid
classDiagram
class ScaffoldApplication {
+main(args)
}
class SpringBootApplication {
<<annotation>>
}
class ComponentScan {
<<annotation>>
basePackages : string[]
}
class MapperScan {
<<annotation>>
value : string
}
ScaffoldApplication --> SpringBootApplication : "注解驱动"
ScaffoldApplication --> ComponentScan : "指定扫描包"
ScaffoldApplication --> MapperScan : "扫描Mapper接口"
```

**图表来源** 
- [backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java:11-18](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java#L11-L18)

**章节来源**
- [backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java:11-18](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java#L11-L18)

### 配置文件组织与环境分离
- 默认配置：api模块src/main/resources/application.yml定义服务器端口、数据源与MyBatis驼峰映射开关。
- 环境变量注入：所有敏感或环境相关值通过${VAR:default}形式注入，便于在不同环境（开发、测试、生产）通过环境变量覆盖。
- 测试配置：business-test模块提供独立的application.yml，隔离测试数据源与行为。
- 推荐策略：
  - 将公共配置放在application.yml，环境差异通过application-{profile}.yml或外部配置文件覆盖。
  - 使用环境变量或配置中心（如Nacos/Apollo）集中管理敏感信息与动态配置。
  - 避免在代码中硬编码任何环境相关值。

```mermaid
flowchart TD
A["应用启动"] --> B["加载application.yml"]
B --> C{"存在环境变量?"}
C --> |是| D["用环境变量覆盖默认值"]
C --> |否| E["使用默认值"]
D --> F["数据源/端口生效"]
E --> F
```

**图表来源** 
- [backend/api/src/main/resources/application.yml:3-15](file://backend/api/src/main/resources/application.yml#L3-L15)
- [backend/business-test/src/test/resources/application.yml:3-12](file://backend/business-test/src/test/resources/application.yml#L3-L12)

**章节来源**
- [backend/api/src/main/resources/application.yml:3-15](file://backend/api/src/main/resources/application.yml#L3-L15)
- [backend/business-test/src/test/resources/application.yml:3-12](file://backend/business-test/src/test/resources/application.yml#L3-L12)

### 资源过滤、配置文件合并与依赖优化
- 资源过滤：当前仓库未启用maven-resources-plugin的filtering功能；如需替换占位符，可在父POM或模块POM中启用并配置include/exclude规则。
- 配置文件合并：Spring Boot默认按优先级合并多个application*.yml与外部配置文件；可通过spring.config.location或命令行参数指定加载顺序。
- 依赖优化：
  - 使用dependencyManagement统一管理版本，避免冲突。
  - 将仅运行时需要的依赖（如MySQL驱动）标记为runtime scope，减小编译期依赖体积。
  - 按需引入starter，避免引入不必要的自动装配。

**章节来源**
- [backend/pom.xml:44-67](file://backend/pom.xml#L44-L67)
- [backend/domain/pom.xml:13-17](file://backend/domain/pom.xml#L13-L17)

### 生产环境打包最佳实践
- 构建命令：使用mvn -B clean package -DskipTests生成稳定产物；CI中已使用mvn -B clean verify进行质量门禁。
- 安全加固：
  - 禁止将敏感信息写入仓库，全部通过环境变量或密钥管理服务注入。
  - 对JAR进行签名与校验，部署前进行漏洞扫描。
- 性能优化：
  - 启用分层JAR（spring-boot-maven-plugin支持），提升镜像构建与部署效率。
  - 调整JVM参数（堆大小、GC策略）与线程池配置，匹配实际负载。
  - 关闭调试与日志调试级别，减少I/O开销。
- 可观测性：
  - 接入健康检查端点与指标采集（如Actuator），配合监控告警。
  - 结构化日志输出，便于集中收集与分析。

**章节来源**
- [.github/workflows/ci.yml:50-53](file://.github/workflows/ci.yml#L50-L53)

## 依赖分析
下图展示各模块间的依赖关系与构建边界，有助于理解打包时依赖如何被纳入最终JAR。

```mermaid
graph LR
FW["scaffold-framework"] --> API["scaffold-api"]
DOM["scaffold-domain"] --> API
BUS["scaffold-business"] --> API
FW --> BUS
FW --> DOM
BUS --> DOM
```

**图表来源** 
- [backend/api/pom.xml:13-17](file://backend/api/pom.xml#L13-L17)
- [backend/business/pom.xml:13-17](file://backend/business/pom.xml#L13-L17)
- [backend/domain/pom.xml:13-17](file://backend/domain/pom.xml#L13-L17)

**章节来源**
- [backend/api/pom.xml:13-17](file://backend/api/pom.xml#L13-L17)
- [backend/business/pom.xml:13-17](file://backend/business/pom.xml#L13-L17)
- [backend/domain/pom.xml:13-17](file://backend/domain/pom.xml#L13-L17)

## 性能考虑
- 构建阶段：
  - 使用增量构建与本地缓存（Maven仓库、插件缓存）缩短构建时间。
  - 并行执行任务（谨慎评估依赖顺序）以提升CI吞吐。
- 运行阶段：
  - 合理设置线程池、连接池大小，避免资源争用。
  - 启用G1GC或ZGC，依据延迟与吞吐目标调优。
  - 预热关键Bean与数据库连接，降低冷启动耗时。
- 资源与内存：
  - 控制静态资源与日志文件大小，定期归档清理。
  - 使用对象池与复用策略减少频繁分配。

[本节为通用指导，不直接分析具体文件]

## 故障排查指南
- 无法启动或找不到主类：
  - 确认spring-boot-maven-plugin已配置mainClass且指向正确的全限定类名。
- 数据源连接失败：
  - 检查环境变量是否注入成功，application.yml中的占位符是否正确。
  - 验证数据库地址、用户名、密码及驱动类名。
- 配置文件未生效：
  - 确认是否存在同名更高优先级的配置文件覆盖。
  - 使用命令行参数或外部配置文件明确指定加载顺序。
- 依赖冲突：
  - 使用mvn dependency:tree查看依赖树，必要时排除或升级版本。

**章节来源**
- [backend/api/pom.xml:18-28](file://backend/api/pom.xml#L18-L28)
- [backend/api/src/main/resources/application.yml:3-15](file://backend/api/src/main/resources/application.yml#L3-L15)

## 结论
本仓库通过Maven多模块与spring-boot-maven插件实现了标准化的Spring Boot应用打包流程。借助环境变量与模块化配置，能够灵活适配不同环境；通过CI质量门禁保障构建稳定性。生产环境建议进一步引入分层JAR、依赖管理与安全加固措施，以获得更好的性能与可维护性。

## 附录
- 常用命令参考：
  - 构建并验证：mvn -B clean verify
  - 生成可执行JAR：mvn -B clean package
  - 跳过测试快速构建：mvn -B clean package -DskipTests
- 环境变量示例：
  - SERVER_PORT、DB_URL、DB_USERNAME、DB_PASSWORD

[本节为补充信息，不直接分析具体文件]