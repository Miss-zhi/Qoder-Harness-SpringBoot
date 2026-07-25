# API开发最佳实践

<cite>
**本文引用的文件**   
- [ScaffoldApplication.java](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java)
- [ApiResponse.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java)
- [ApiRequestException.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java)
- [GlobalExceptionHandler.java](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java)
- [application.yml](file://backend/api/src/main/resources/application.yml)
- [BaseEntity.java](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java)
- [PageQuery.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)
- [PageResult.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)
- [Result.java](file://backend/framework/src/main/java/com/scaffold/framework/Result.java)
- [Tuple2.java](file://backend/framework/src/main/java/com/scaffold/framework/truple/Tuple2.java)
- [CodeQualityTest.java](file://backend/backend-test/src/test/java/com/scaffold/architecture/CodeQualityTest.java)
- [LayerDependencyTest.java](file://backend/backend-test/src/test/java/com/scaffold/architecture/LayerDependencyTest.java)
- [AbstractBusinessIT.java](file://backend/business-test/src/test/java/com/scaffold/business/test/AbstractBusinessIT.java)
- [ci.yml](file://.github/workflows/ci.yml)
</cite>

## 目录
1. [简介](#简介)
2. [项目结构](#项目结构)
3. [核心组件](#核心组件)
4. [架构总览](#架构总览)
5. [详细组件分析](#详细组件分析)
6. [依赖关系分析](#依赖关系分析)
7. [性能考虑](#性能考虑)
8. [故障排查指南](#故障排查指南)
9. [结论](#结论)
10. [附录](#附录)

## 简介
本指南面向API开发者，结合仓库中的Spring Boot后端模板与测试基础设施，系统化阐述RESTful API设计原则、文档化策略、安全实践、性能优化以及代码质量与测试规范。内容覆盖资源命名、HTTP语义、版本管理、统一响应体、异常处理、分页模型、分层约束、CI流水线与覆盖率等关键主题，帮助团队建立可维护、可扩展且高可用的API体系。

## 项目结构
本项目采用多模块Maven工程，前后端分离：
- backend/api：Web层入口、全局异常处理、统一响应体
- backend/domain：领域通用模型（基础实体、分页）
- backend/framework：框架通用工具（结果封装、元组）
- backend/business：业务服务实现（待填充）
- backend/backend-test：架构与代码质量测试（ArchUnit）
- backend/business-test：集成测试基类（基于JDBC的SQL验证）
- web：前端应用（TypeScript/Vite）
- .github/workflows/ci.yml：CI流水线（构建、检查、测试、覆盖率上报）

```mermaid
graph TB
subgraph "后端"
A["api: Web层<br/>统一响应/异常"] --> B["business: 业务服务"]
B --> C["domain: 领域模型<br/>BaseEntity/Page*"]
C --> D["framework: 通用工具<br/>Result/Tuple2"]
end
E["CI: GitHub Actions"] --> A
E --> B
E --> C
E --> D
```

**图表来源** 
- [ScaffoldApplication.java:1-19](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java#L1-L19)
- [application.yml:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)
- [ci.yml:1-81](file://.github/workflows/ci.yml#L1-L81)

**章节来源**
- [ScaffoldApplication.java:1-19](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java#L1-L19)
- [application.yml:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)

## 核心组件
- 统一响应体：提供成功/失败的标准返回结构，便于前端一致解析
- 全局异常处理器：集中捕获参数错误、业务异常与运行时异常，输出统一格式
- 领域基础实体：统一的ID与时间戳字段，保证审计与一致性
- 分页模型：查询参数与结果封装，避免N+1与大页问题
- 框架工具：通用结果封装与元组类型，提升表达力

**章节来源**
- [ApiResponse.java:1-37](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java#L1-L37)
- [GlobalExceptionHandler.java:1-31](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java#L1-L31)
- [ApiRequestException.java:1-23](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java#L1-L23)
- [BaseEntity.java:1-18](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java#L1-L18)
- [PageQuery.java:1-24](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java#L1-L24)
- [PageResult.java:1-29](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java#L1-L29)
- [Result.java:1-28](file://backend/framework/src/main/java/com/scaffold/framework/Result.java#L1-L28)
- [Tuple2.java:1-31](file://backend/framework/src/main/java/com/scaffold/framework/truple/Tuple2.java#L1-L31)

## 架构总览
系统遵循“API -> Service -> Domain”单向依赖的分层架构，通过ArchUnit在CI中强制校验，确保边界清晰、耦合可控。

```mermaid
classDiagram
class ScaffoldApplication {
+main(args)
}
class GlobalExceptionHandler {
+handleIllegalArgument(e) ApiResponse
+handleApiRequest(e) ApiResponse
+handleRuntime(e) ApiResponse
}
class ApiResponse~T~ {
+code int
+message String
+data T
+success(data) ApiResponse
+error(code,message) ApiResponse
}
class ApiRequestException {
+code int
+getCode() int
}
class BaseEntity {
+id Long
+createdAt Long
+updatedAt Long
}
class PageQuery {
+pageNo int
+pageSize int
+getOffset() int
}
class PageResult~T~ {
+list T[]
+total long
+pageNo int
+pageSize int
+getTotalPages() int
}
class Result~T~ {
+code int
+message String
+data T
+success(data) Result
+error(code,message) Result
}
class Tuple2~T1,T2~ {
+item1 T1
+item2 T2
+of(item1,item2) Tuple2
}
ScaffoldApplication --> GlobalExceptionHandler : "启用"
GlobalExceptionHandler --> ApiResponse : "返回"
GlobalExceptionHandler --> ApiRequestException : "捕获"
PageResult --> PageQuery : "配合使用"
```

**图表来源** 
- [ScaffoldApplication.java:1-19](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java#L1-L19)
- [GlobalExceptionHandler.java:1-31](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java#L1-L31)
- [ApiResponse.java:1-37](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java#L1-L37)
- [ApiRequestException.java:1-23](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java#L1-L23)
- [BaseEntity.java:1-18](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java#L1-L18)
- [PageQuery.java:1-24](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java#L1-L24)
- [PageResult.java:1-29](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java#L1-L29)
- [Result.java:1-28](file://backend/framework/src/main/java/com/scaffold/framework/Result.java#L1-L28)
- [Tuple2.java:1-31](file://backend/framework/src/main/java/com/scaffold/framework/truple/Tuple2.java#L1-L31)

## 详细组件分析

### RESTful API设计与版本管理
- 资源命名：使用名词复数表示集合，路径层级扁平化，避免动词；示例：/users、/orders/{orderId}
- HTTP语义：GET只读、POST创建、PUT全量更新、PATCH部分更新、DELETE删除；状态码与语义一致
- 版本策略：优先通过URL前缀或请求头进行版本控制，如/v1/users；保持向后兼容，废弃接口需公告与过渡期
- 统一响应体：所有接口返回统一结构，包含code、message、data，便于前端统一处理

**章节来源**
- [ApiResponse.java:1-37](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java#L1-L37)

### 全局异常处理与错误码
- 参数校验失败：抛出IllegalArgumentException，映射为400与统一错误体
- 业务异常：自定义ApiRequestException携带业务错误码与消息
- 运行时异常：兜底捕获并返回500，避免泄露堆栈信息
- 建议：定义错误码字典，区分客户端错误与服务端错误，便于监控与排障

```mermaid
sequenceDiagram
participant Client as "客户端"
participant Controller as "Controller"
participant Handler as "GlobalExceptionHandler"
participant Resp as "ApiResponse"
Client->>Controller : "发起请求"
Controller-->>Handler : "抛出异常(参数/业务/运行时)"
Handler->>Resp : "构造统一响应体"
Handler-->>Client : "返回HTTP状态码+统一JSON"
```

**图表来源** 
- [GlobalExceptionHandler.java:1-31](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java#L1-L31)
- [ApiResponse.java:1-37](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java#L1-L37)
- [ApiRequestException.java:1-23](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java#L1-L23)

**章节来源**
- [GlobalExceptionHandler.java:1-31](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java#L1-L31)
- [ApiRequestException.java:1-23](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java#L1-L23)

### 分页查询与数据模型
- 查询参数：PageQuery提供pageNo、pageSize及offset计算，默认页大小限制防止大页
- 返回结构：PageResult包含list、total、分页信息，并提供totalPages计算
- 最佳实践：服务端限制最大pageSize，避免恶意请求导致内存溢出

```mermaid
flowchart TD
Start(["接收分页请求"]) --> Validate["校验 pageNo/pageSize"]
Validate --> Valid{"参数有效?"}
Valid --> |否| ReturnError["返回参数错误"]
Valid --> |是| CalcOffset["计算 offset = (pageNo-1)*pageSize"]
CalcOffset --> QueryDB["执行分页查询"]
QueryDB --> BuildResult["组装 PageResult"]
BuildResult --> Return["返回分页结果"]
```

**图表来源** 
- [PageQuery.java:1-24](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java#L1-L24)
- [PageResult.java:1-29](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java#L1-L29)

**章节来源**
- [PageQuery.java:1-24](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java#L1-L24)
- [PageResult.java:1-29](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java#L1-L29)

### 领域基础实体与审计字段
- BaseEntity提供id、createdAt、updatedAt，统一实体基线
- 建议：在持久层自动填充时间戳，避免业务逻辑污染

**章节来源**
- [BaseEntity.java:1-18](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java#L1-L18)

### 框架工具与通用类型
- Result：通用结果封装，适合非Web场景或内部调用
- Tuple2：轻量二元组，用于方法返回多值场景

**章节来源**
- [Result.java:1-28](file://backend/framework/src/main/java/com/scaffold/framework/Result.java#L1-L28)
- [Tuple2.java:1-31](file://backend/framework/src/main/java/com/scaffold/framework/truple/Tuple2.java#L1-L31)

### API文档生成（Swagger/OpenAPI）
- 建议在Controller层添加注解描述接口，生成OpenAPI规范
- 推荐工具：springdoc-openapi或Knife4j，集成后自动生成在线文档与SDK
- 文档内容：路径、方法、参数、响应体、错误码、示例

[本节为概念性说明，不直接分析具体文件]

### API安全实践
- 输入验证：使用JSR-303/Bean Validation对请求体与参数校验，结合全局异常处理返回统一错误
- SQL注入防护：使用预编译语句或ORM参数绑定，禁止字符串拼接SQL
- XSS防护：对输出内容进行转义，设置合适的Content-Type与CSP
- 敏感配置：数据库密码等从环境变量或配置中心读取，禁止硬编码

**章节来源**
- [application.yml:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)
- [CodeQualityTest.java:1-88](file://backend/backend-test/src/test/java/com/scaffold/architecture/CodeQualityTest.java#L1-L88)

### 代码质量与架构约束（ArchUnit）
- 禁止System.out/err，强制日志框架
- 禁止硬编码密钥，要求从配置读取
- Entity必须继承BaseEntity
- Controller命名规范
- Service不得返回Web对象
- 分层依赖方向与无循环依赖

```mermaid
flowchart TD
A["导入包扫描 com.scaffold"] --> B["规则1: 禁止 System.out/err"]
A --> C["规则2: 禁止硬编码密钥"]
A --> D["规则3: Entity继承BaseEntity"]
A --> E["规则4: Controller命名规范"]
A --> F["规则5: Service不返回Web对象"]
A --> G["分层依赖与无循环依赖"]
```

**图表来源** 
- [CodeQualityTest.java:1-88](file://backend/backend-test/src/test/java/com/scaffold/architecture/CodeQualityTest.java#L1-L88)
- [LayerDependencyTest.java:1-82](file://backend/backend-test/src/test/java/com/scaffold/architecture/LayerDependencyTest.java#L1-L82)

**章节来源**
- [CodeQualityTest.java:1-88](file://backend/backend-test/src/test/java/com/scaffold/architecture/CodeQualityTest.java#L1-L88)
- [LayerDependencyTest.java:1-82](file://backend/backend-test/src/test/java/com/scaffold/architecture/LayerDependencyTest.java#L1-L82)

### 单元测试与集成测试规范
- 单元测试：针对Service与工具类，Mock外部依赖，断言行为
- 集成测试：基于AbstractBusinessIT，使用JDBC执行setup.sql与verify.sql，断言数据库状态
- 测试数据：隔离环境，每次测试前清理数据，保证幂等与可重复

```mermaid
sequenceDiagram
participant Test as "集成测试"
participant Base as "AbstractBusinessIT"
participant DB as "MySQL"
Test->>Base : "runSetup(scenario)"
Base->>DB : "执行 setup.sql"
Test->>Base : "runVerify(scenario)"
Base->>DB : "执行 verify.sql 并比对期望"
DB-->>Base : "返回检查结果"
Base-->>Test : "断言通过/失败"
```

**图表来源** 
- [AbstractBusinessIT.java:1-91](file://backend/business-test/src/test/java/com/scaffold/business/test/AbstractBusinessIT.java#L1-L91)

**章节来源**
- [AbstractBusinessIT.java:1-91](file://backend/business-test/src/test/java/com/scaffold/business/test/AbstractBusinessIT.java#L1-L91)

## 依赖关系分析
- 启动类扫描范围涵盖api、business、domain三层，Mapper扫描domain.mapper
- 分层依赖由ArchUnit强制，确保Domain不依赖上层，Controller不直连Mapper
- CI流水线集成Checkstyle、ArchUnit、JaCoCo与集成测试，保障质量门

```mermaid
graph LR
API["api 模块"] --> SERVICE["business 模块"]
SERVICE --> DOMAIN["domain 模块"]
DOMAIN --> FRAMEWORK["framework 模块"]
CI[".github/workflows/ci.yml"] --> API
CI --> SERVICE
CI --> DOMAIN
CI --> FRAMEWORK
```

**图表来源** 
- [ScaffoldApplication.java:1-19](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java#L1-L19)
- [ci.yml:1-81](file://.github/workflows/ci.yml#L1-L81)

**章节来源**
- [ScaffoldApplication.java:1-19](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java#L1-L19)
- [ci.yml:1-81](file://.github/workflows/ci.yml#L1-L81)

## 性能考虑
- 缓存策略：热点数据使用Redis缓存，合理设置过期时间与缓存穿透/雪崩防护
- 数据库优化：分页查询限制pageSize，索引命中查询条件，避免SELECT *
- 连接池：合理配置HikariCP连接池大小与超时
- 监控：接入APM或指标采集，监控响应时间、QPS、错误率与慢查询

[本节为通用指导，不直接分析具体文件]

## 故障排查指南
- 常见错误：参数校验失败、业务异常、运行时异常，均通过全局异常处理器统一返回
- 定位步骤：查看统一响应体的code与message，结合日志定位异常点
- 配置问题：数据库连接失败时检查环境变量与application.yml配置项
- 测试问题：集成测试失败时检查setup.sql与verify.sql的正确性与数据准备

**章节来源**
- [GlobalExceptionHandler.java:1-31](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java#L1-L31)
- [application.yml:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)

## 结论
通过统一响应体、全局异常处理、领域基础模型与分页模型，结合ArchUnit与CI质量门，本项目建立了稳健的API开发基线。建议在后续迭代中持续完善接口文档、安全加固与性能监控，形成闭环的工程化体系。

[本节为总结性内容，不直接分析具体文件]

## 附录
- 配置项说明：服务器端口、数据库连接、MyBatis驼峰映射等
- 启动方式：运行ScaffoldApplication.main，加载Spring Boot应用
- 质量门禁：mvn verify触发Checkstyle、ArchUnit、JaCoCo与集成测试

**章节来源**
- [application.yml:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)
- [ScaffoldApplication.java:1-19](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java#L1-L19)
- [ci.yml:1-81](file://.github/workflows/ci.yml#L1-L81)