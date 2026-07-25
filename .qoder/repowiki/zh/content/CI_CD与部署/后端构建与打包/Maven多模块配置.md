# Maven多模块配置

<cite>
**本文引用的文件**
- [backend/pom.xml](file://backend/pom.xml)
- [backend/api/pom.xml](file://backend/api/pom.xml)
- [backend/business/pom.xml](file://backend/business/pom.xml)
- [backend/domain/pom.xml](file://backend/domain/pom.xml)
- [backend/framework/pom.xml](file://backend/framework/pom.xml)
- [backend/business-test/pom.xml](file://backend/business-test/pom.xml)
- [backend/backend-test/pom.xml](file://backend/backend-test/pom.xml)
- [backend/coverage/pom.xml](file://backend/coverage/pom.xml)
- [backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java)
- [backend/framework/src/main/java/com/scaffold/framework/Result.java](file://backend/framework/src/main/java/com/scaffold/framework/Result.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java)
</cite>

## 目录
1. [简介](#简介)
2. [项目结构](#项目结构)
3. [核心组件](#核心组件)
4. [架构总览](#架构总览)
5. [详细组件分析](#详细组件分析)
6. [依赖关系与版本管理](#依赖关系与版本管理)
7. [构建顺序与依赖解析机制](#构建顺序与依赖解析机制)
8. [性能与质量保障](#性能与质量保障)
9. [故障排查指南](#故障排查指南)
10. [结论](#结论)

## 简介
本文件面向Maven多模块工程，系统化说明聚合根pom.xml的配置结构与最佳实践，涵盖：
- 项目元数据、模块声明、属性管理与依赖管理
- 各子模块职责划分（api、business、domain、framework）
- 模块间依赖关系与版本管理策略
- dependencyManagement的作用与使用方式，以及避免版本冲突的方法
- 模块构建顺序与依赖解析机制
- 覆盖率聚合与质量门禁的集成方式

## 项目结构
后端采用分层+领域驱动的多模块组织，聚合根位于 backend/pom.xml，包含以下模块：
- framework：基础框架支持（通用工具类、统一返回体等）
- domain：领域模型与持久化相关（实体、分页、MyBatis集成）
- business：业务逻辑层（服务实现）
- api：接口层（Web控制器、应用启动器）
- business-test：业务集成测试
- backend-test：API集成测试与架构规则校验（ArchUnit）
- coverage：跨模块JaCoCo覆盖率聚合与硬门禁

```mermaid
graph TB
subgraph "聚合根"
ROOT["backend/pom.xml"]
end
subgraph "源码模块"
FW["framework/pom.xml<br/>scaffold-framework"]
DM["domain/pom.xml<br/>scaffold-domain"]
BUS["business/pom.xml<br/>scaffold-business"]
API["api/pom.xml<br/>scaffold-api"]
end
subgraph "测试与质量"
BT["business-test/pom.xml<br/>scaffold-business-test"]
ABT["backend-test/pom.xml<br/>scaffold-backend-test"]
COV["coverage/pom.xml<br/>scaffold-coverage"]
end
ROOT --> FW
ROOT --> DM
ROOT --> BUS
ROOT --> API
ROOT --> BT
ROOT --> ABT
ROOT --> COV
API --> BUS
BUS --> DM
DM --> FW
BT --> BUS
ABT --> API
COV --> API
COV --> BUS
COV --> DM
COV --> FW
```

**图表来源**
- [backend/pom.xml:21-29](file://backend/pom.xml#L21-L29)
- [backend/api/pom.xml:13-17](file://backend/api/pom.xml#L13-L17)
- [backend/business/pom.xml:13-18](file://backend/business/pom.xml#L13-L18)
- [backend/domain/pom.xml:13-17](file://backend/domain/pom.xml#L13-L17)
- [backend/framework/pom.xml:13-14](file://backend/framework/pom.xml#L13-L14)
- [backend/business-test/pom.xml:13-16](file://backend/business-test/pom.xml#L13-16)
- [backend/backend-test/pom.xml:13-23](file://backend/backend-test/pom.xml#L13-23)
- [backend/coverage/pom.xml:32-53](file://backend/coverage/pom.xml#L32-L53)

**章节来源**
- [backend/pom.xml:1-130](file://backend/pom.xml#L1-L130)

## 核心组件
- 聚合根（backend/pom.xml）
  - 继承Spring Boot父POM，统一管理Java版本、编码、插件与第三方库版本
  - 通过modules声明所有子模块，确保一次性构建
  - 通过properties集中定义共享变量（如mybatis-spring-boot.version、mysql-connector.version、archunit.version、checkstyle.version、jacoco.version等）
  - 通过dependencyManagement集中声明内部模块与外部依赖的版本，避免子模块重复声明version
  - 在build中统一配置Failsafe（集成测试）、Checkstyle（代码风格强制校验）、JaCoCo（覆盖率采集与报告）

- 框架层（framework）
  - 纯JDK工具库，无外部依赖，提供统一返回体Result等公共能力

- 领域层（domain）
  - 基于MyBatis进行数据访问，包含BaseEntity等基础领域类型

- 业务层（business）
  - 依赖framework与domain，承载业务逻辑

- 接口层（api）
  - 依赖spring-boot-starter-web与business，暴露HTTP接口并作为应用入口

- 测试与质量
  - business-test：对business进行集成测试
  - backend-test：对api进行集成测试，并使用ArchUnit进行分层依赖与代码质量规则校验
  - coverage：聚合各模块JaCoCo执行结果，生成合并报告并执行≥85%行覆盖率硬门禁

**章节来源**
- [backend/pom.xml:30-67](file://backend/pom.xml#L30-L67)
- [backend/framework/pom.xml:13-14](file://backend/framework/pom.xml#L13-L14)
- [backend/domain/pom.xml:13-17](file://backend/domain/pom.xml#L13-L17)
- [backend/business/pom.xml:13-18](file://backend/business/pom.xml#L13-18)
- [backend/api/pom.xml:13-17](file://backend/api/pom.xml#L13-L17)
- [backend/business-test/pom.xml:13-16](file://backend/business-test/pom.xml#L13-16)
- [backend/backend-test/pom.xml:13-23](file://backend/backend-test/pom.xml#L13-23)
- [backend/coverage/pom.xml:32-53](file://backend/coverage/pom.xml#L32-L53)

## 架构总览
下图展示了模块间的依赖方向与职责边界。依赖方向自下而上：framework → domain → business → api；测试模块分别覆盖对应功能层；coverage聚合全量覆盖率。

```mermaid
graph LR
FW["framework<br/>公共基础设施"] --> DM["domain<br/>领域模型与持久化"]
DM --> BUS["business<br/>业务逻辑"]
BUS --> API["api<br/>接口层与应用入口"]
BT["business-test<br/>业务集成测试"] --> BUS
ABT["backend-test<br/>API集成测试+ArchUnit"] --> API
COV["coverage<br/>覆盖率聚合与门禁"] --> API
COV --> BUS
COV --> DM
COV --> FW
```

**图表来源**
- [backend/api/pom.xml:13-17](file://backend/api/pom.xml#L13-L17)
- [backend/business/pom.xml:13-18](file://backend/business/pom.xml#L13-18)
- [backend/domain/pom.xml:13-17](file://backend/domain/pom.xml#L13-L17)
- [backend/framework/pom.xml:13-14](file://backend/framework/pom.xml#L13-L14)
- [backend/business-test/pom.xml:13-16](file://backend/business-test/pom.xml#L13-16)
- [backend/backend-test/pom.xml:13-23](file://backend/backend-test/pom.xml#L13-23)
- [backend/coverage/pom.xml:32-53](file://backend/coverage/pom.xml#L32-L53)

## 详细组件分析

### 聚合根（backend/pom.xml）
- 元数据与父POM
  - 继承spring-boot-starter-parent，统一Spring生态依赖版本
  - groupId、artifactId、version、packaging=pom，标识为聚合模块
- 模块声明
  - modules节点列出全部子模块，保证一次构建完成
- 属性管理
  - properties集中定义java.version、编码、第三方库版本（mybatis、mysql、archunit、checkstyle、jacoco等）
- 依赖管理
  - dependencyManagement声明内部模块与关键第三方依赖的版本，子模块引用时不写version即可继承
- 构建插件
  - Failsafe：识别IT结尾的集成测试类
  - Checkstyle：绑定verify阶段，强制代码规范
  - JaCoCo：prepare-agent与report，配合coverage模块做聚合门禁

**章节来源**
- [backend/pom.xml:1-130](file://backend/pom.xml#L1-L130)

### 框架层（framework）
- 定位：纯JDK工具库，无外部依赖
- 典型产物：统一返回体Result<T>，供上层模块复用

**章节来源**
- [backend/framework/pom.xml:1-15](file://backend/framework/pom.xml#L1-L15)
- [backend/framework/src/main/java/com/scaffold/framework/Result.java:1-28](file://backend/framework/src/main/java/com/scaffold/framework/Result.java#L1-L28)

### 领域层（domain）
- 依赖：framework + mybatis-spring-boot-starter + mysql-connector-java（runtime）
- 典型产物：BaseEntity等基础领域类型、Mapper扫描包路径

**章节来源**
- [backend/domain/pom.xml:1-18](file://backend/domain/pom.xml#L1-L18)
- [backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java:1-18](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java#L1-L18)

### 业务层（business）
- 依赖：framework + spring-boot-starter + domain
- 职责：编排领域对象、调用持久化、实现用例

**章节来源**
- [backend/business/pom.xml:1-19](file://backend/business/pom.xml#L1-L19)

### 接口层（api）
- 依赖：framework + spring-boot-starter-web + business
- 职责：REST接口、全局异常处理、应用启动与组件扫描

```mermaid
classDiagram
class ScaffoldApplication {
+main(args)
}
class Result~T~ {
+code : int
+message : String
+data : T
+success(data)
+success()
+error(code, message)
+error(message)
}
class BaseEntity {
+id : Long
+createdAt : Long
+updatedAt : Long
}
ScaffoldApplication --> Result : "使用"
ScaffoldApplication --> BaseEntity : "间接依赖(domain)"
```

**图表来源**
- [backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java:1-19](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java#L1-L19)
- [backend/framework/src/main/java/com/scaffold/framework/Result.java:1-28](file://backend/framework/src/main/java/com/scaffold/framework/Result.java#L1-L28)
- [backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java:1-18](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java#L1-L18)

**章节来源**
- [backend/api/pom.xml:1-29](file://backend/api/pom.xml#L1-L29)
- [backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java:1-19](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java#L1-L19)

### 测试与质量模块
- business-test：依赖business，用于业务集成测试
- backend-test：依赖api，引入ArchUnit进行分层依赖与代码质量规则校验
- coverage：聚合各模块JaCoCo执行数据，生成合并报告并执行≥85%行覆盖率门禁

**章节来源**
- [backend/business-test/pom.xml:1-17](file://backend/business-test/pom.xml#L1-L17)
- [backend/backend-test/pom.xml:1-24](file://backend/backend-test/pom.xml#L1-L24)
- [backend/coverage/pom.xml:1-183](file://backend/coverage/pom.xml#L1-L183)

## 依赖关系与版本管理

### 模块依赖关系
- api → business → domain → framework
- business-test → business
- backend-test → api
- coverage → api + business + domain + framework（仅用于收集编译产物与执行数据）

```mermaid
graph TD
API["scaffold-api"] --> BUS["scaffold-business"]
BUS --> DM["scaffold-domain"]
DM --> FW["scaffold-framework"]
BT["scaffold-business-test"] --> BUS
ABT["scaffold-backend-test"] --> API
COV["scaffold-coverage"] --> API
COV --> BUS
COV --> DM
COV --> FW
```

**图表来源**
- [backend/api/pom.xml:13-17](file://backend/api/pom.xml#L13-L17)
- [backend/business/pom.xml:13-18](file://backend/business/pom.xml#L13-18)
- [backend/domain/pom.xml:13-17](file://backend/domain/pom.xml#L13-L17)
- [backend/framework/pom.xml:13-14](file://backend/framework/pom.xml#L13-L14)
- [backend/business-test/pom.xml:13-16](file://backend/business-test/pom.xml#L13-16)
- [backend/backend-test/pom.xml:13-23](file://backend/backend-test/pom.xml#L13-23)
- [backend/coverage/pom.xml:32-53](file://backend/coverage/pom.xml#L32-L53)

### 版本管理策略
- 统一父POM：聚合根继承spring-boot-starter-parent，锁定Spring生态基线
- 属性集中：通过properties集中声明版本号，便于升级与维护
- dependencyManagement：在聚合根中声明内部模块与关键第三方依赖版本，子模块引用时不写version，避免版本漂移
- 运行时依赖隔离：如mysql-connector-java在domain中声明为runtime，避免污染编译期依赖

**章节来源**
- [backend/pom.xml:30-67](file://backend/pom.xml#L30-L67)
- [backend/domain/pom.xml:13-17](file://backend/domain/pom.xml#L13-L17)

### dependencyManagement的作用与使用方式
- 作用
  - 集中声明依赖版本，消除子模块中的冗余version
  - 统一依赖树，避免不同模块引入不同版本导致冲突
  - 提高可维护性，升级只需修改一处
- 使用方式
  - 在聚合根的dependencyManagement中声明groupId、artifactId、version
  - 子模块直接以groupId+artifactId引用，无需指定version
- 避免版本冲突
  - 优先使用父POM或聚合根的dependencyManagement提供的版本
  - 若必须覆盖，谨慎使用exclusions或scope控制，避免破坏依赖树一致性
  - 借助Maven依赖树分析命令定位冲突来源（例如mvn dependency:tree）

**章节来源**
- [backend/pom.xml:44-67](file://backend/pom.xml#L44-L67)

## 构建顺序与依赖解析机制

### 构建顺序
- Maven根据模块依赖关系自动确定构建顺序，先构建被依赖模块，再构建依赖方
- 聚合根通过modules声明参与构建的模块，执行mvn install/package会按依赖拓扑排序依次构建

```mermaid
flowchart TD
Start(["开始构建"]) --> Resolve["解析依赖图"]
Resolve --> Order["拓扑排序构建顺序"]
Order --> BuildFW["构建 framework"]
BuildFW --> BuildDM["构建 domain"]
BuildDM --> BuildBUS["构建 business"]
BuildBUS --> BuildAPI["构建 api"]
BuildAPI --> BuildTests["构建测试模块"]
BuildTests --> Coverage["执行覆盖率聚合与门禁"]
Coverage --> End(["结束"])
```

**图表来源**
- [backend/pom.xml:21-29](file://backend/pom.xml#L21-L29)
- [backend/coverage/pom.xml:32-53](file://backend/coverage/pom.xml#L32-L53)

### 依赖解析机制
- 本地仓库优先：Maven优先从本地仓库解析依赖
- 远程仓库回退：本地不存在则从配置的远程仓库下载
- 传递依赖：根据依赖树递归解析，遇到版本冲突时遵循“最近者优先”原则
- scope影响：compile默认传递，test/runtime/provided等限制传递范围

**章节来源**
- [backend/pom.xml:44-67](file://backend/pom.xml#L44-L67)

## 性能与质量保障
- 集成测试：Failsafe插件识别IT类，独立于单元测试生命周期
- 代码规范：Checkstyle在verify阶段强制执行，失败即阻断构建
- 覆盖率门禁：coverage模块合并各模块jacoco.exec，生成聚合报告并检查≥85%行覆盖率

```mermaid
sequenceDiagram
participant Dev as "开发者"
participant MVN as "Maven"
participant CP as "Checkstyle"
participant JT as "JaCoCo"
participant COV as "Coverage聚合"
Dev->>MVN : 执行 mvn verify
MVN->>CP : 运行代码规范检查
CP-->>MVN : 检查结果
MVN->>JT : prepare-agent/report
JT-->>MVN : 单模块覆盖率数据
MVN->>COV : 合并exec并生成报告
COV-->>MVN : 覆盖率门禁结果(≥85%)
MVN-->>Dev : 构建成功/失败
```

**图表来源**
- [backend/pom.xml:68-129](file://backend/pom.xml#L68-L129)
- [backend/coverage/pom.xml:98-170](file://backend/coverage/pom.xml#L98-L170)

**章节来源**
- [backend/pom.xml:68-129](file://backend/pom.xml#L68-L129)
- [backend/coverage/pom.xml:98-170](file://backend/coverage/pom.xml#L98-L170)

## 故障排查指南
- 依赖冲突
  - 现象：编译或运行时报类找不到/方法签名不一致
  - 排查：使用mvn dependency:tree查看依赖树，定位冲突来源；在聚合根dependencyManagement统一版本
- 版本未生效
  - 现象：子模块仍使用旧版本
  - 排查：确认子模块未显式声明version；清理本地仓库缓存后重试
- 覆盖率门禁失败
  - 现象：coverage模块构建失败
  - 排查：检查是否执行了完整测试；确认jacoco.exec已合并；调整excludes或提升覆盖率
- 集成测试未执行
  - 现象：IT类未被发现
  - 排查：确认Failsafe插件配置includes包含**/*IT.java；命名符合约定

**章节来源**
- [backend/pom.xml:68-129](file://backend/pom.xml#L68-L129)
- [backend/coverage/pom.xml:98-170](file://backend/coverage/pom.xml#L98-L170)

## 结论
该Maven多模块工程通过聚合根统一管理元数据、属性与依赖版本，清晰划分框架、领域、业务与接口层职责，结合dependencyManagement有效避免版本冲突。构建流程中集成Checkstyle与JaCoCo，并通过coverage模块实现跨模块覆盖率聚合与硬门禁，形成稳定、可维护、质量可控的工程体系。建议后续新增模块遵循现有依赖方向与版本管理策略，持续保持依赖树一致性与质量门禁有效性。