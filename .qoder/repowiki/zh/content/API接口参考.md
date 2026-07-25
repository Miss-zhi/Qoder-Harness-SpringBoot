# API接口参考

<cite>
**本文引用的文件**
- [ApiResponse.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java)
- [GlobalExceptionHandler.java](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java)
- [ApiRequestException.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java)
- [Result.java](file://backend/framework/src/main/java/com/scaffold/framework/Result.java)
- [PageQuery.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)
- [PageResult.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)
- [BaseEntity.java](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java)
- [ScaffoldApplication.java](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java)
- [application.yml](file://backend/api/src/main/resources/application.yml)
- [http.ts](file://web/src/infra/http.ts)
- [pom.xml](file://backend/pom.xml)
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
本文件为后端脚手架模板的API接口参考文档，面向前后端开发人员，统一规范RESTful API设计、响应格式、异常处理、分页查询与通用能力。当前仓库尚未实现具体业务控制器，但已提供统一的响应封装、全局异常处理、分页模型与前端HTTP拦截器，可作为接口契约的基础。

## 项目结构
- 后端采用多模块Maven工程，包含api、business、framework、domain等模块；Spring Boot应用入口位于api模块，扫描范围覆盖api、business、domain包。
- 统一响应体在api模块中定义，框架层Result在framework模块中提供，领域层PageQuery/PageResult在domain模块中提供。
- 前端使用Vite+React，通过axios创建实例并配置统一拦截器，自动解包code=200的数据或抛出错误。

```mermaid
graph TB
subgraph "后端"
A["api 模块<br/>统一响应/异常"] --> B["framework 模块<br/>Result封装"]
A --> C["domain 模块<br/>分页/基础实体"]
D["ScaffoldApplication<br/>启动类"] --> A
E["application.yml<br/>服务端口/数据源/MyBatis"] --> D
end
subgraph "前端"
F["http.ts<br/>axios实例与拦截器"]
end
F --> A
```

**图示来源**
- [ScaffoldApplication.java:11-18](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java#L11-L18)
- [application.yml:3-15](file://backend/api/src/main/resources/application.yml#L3-L15)

**章节来源**
- [ScaffoldApplication.java:11-18](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java#L11-L18)
- [application.yml:3-15](file://backend/api/src/main/resources/application.yml#L3-L15)
- [pom.xml:21-29](file://backend/pom.xml#L21-L29)

## 核心组件
- 统一响应体 ApiResponse：所有HTTP响应均使用该结构，包含code、message、data三个字段，并提供success/error静态工厂方法。
- 框架结果封装 Result：framework模块提供的通用结果封装，结构与ApiResponse一致，便于跨层复用。
- 全局异常处理器 GlobalExceptionHandler：集中捕获非法参数、自定义请求异常和运行时异常，统一返回ApiResponse。
- 自定义异常 ApiRequestException：用于携带业务错误码与消息，便于上层抛出并在异常处理器中转换为标准响应。
- 分页模型 PageQuery/PageResult：提供页码、每页大小、偏移量计算及分页结果封装（含totalPages计算）。
- 基础实体 BaseEntity：抽象实体，包含id、createdAt、updatedAt等通用字段，供领域实体继承。

**章节来源**
- [ApiResponse.java:6-37](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java#L6-L37)
- [Result.java:6-28](file://backend/framework/src/main/java/com/scaffold/framework/Result.java#L6-L28)
- [GlobalExceptionHandler.java:11-31](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java#L11-L31)
- [ApiRequestException.java:6-23](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java#L6-L23)
- [PageQuery.java:6-24](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java#L6-L24)
- [PageResult.java:8-29](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java#L8-L29)
- [BaseEntity.java:6-18](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java#L6-L18)

## 架构总览
下图展示了从前端发起请求到后端统一异常处理的完整流程，以及响应体的统一封装方式。

```mermaid
sequenceDiagram
participant FE as "前端 http.ts"
participant API as "Spring MVC Controller(待实现)"
participant EX as "GlobalExceptionHandler"
participant RS as "ApiResponse/Result"
FE->>API : "HTTP 请求(GET/POST/PUT/DELETE)"
API-->>EX : "抛出异常(如 IllegalArgumentException / ApiRequestException / RuntimeException)"
EX->>RS : "构造 ApiResponse(code, message, data)"
EX-->>FE : "HTTP 状态码 + JSON 响应体"
FE->>FE : "拦截器判断 code=200 则解包 data，否则抛错"
```

**图示来源**
- [GlobalExceptionHandler.java:14-31](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java#L14-L31)
- [ApiResponse.java:22-32](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java#L22-L32)
- [http.ts:8-25](file://web/src/infra/http.ts#L8-L25)

## 详细组件分析

### 统一响应格式 ApiResponse
- 字段说明
  - code：业务状态码，成功固定为200
  - message：提示信息
  - data：业务数据，可为任意类型
- 使用建议
  - 成功返回：调用 success(data) 或 success()
  - 失败返回：调用 error(code, message)
- 前端约定
  - 当响应体包含code字段且code=200时，自动解包data；否则视为错误并抛出异常

```mermaid
classDiagram
class ApiResponse_T_ {
+int code
+String message
+T data
+success(data) ApiResponse_T_
+success() ApiResponse_T_
+error(code, message) ApiResponse_T_
}
```

**图示来源**
- [ApiResponse.java:6-37](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java#L6-L37)

**章节来源**
- [ApiResponse.java:6-37](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java#L6-L37)
- [http.ts:8-25](file://web/src/infra/http.ts#L8-L25)

### 框架结果封装 Result
- 与ApiResponse结构一致，提供success/error静态方法，便于在Service/Repository层返回统一结果。
- 建议在Controller层将Result转换为ApiResponse进行对外暴露。

```mermaid
classDiagram
class Result_T_ {
+int code
+String message
+T data
+success(data) Result_T_
+success() Result_T_
+error(code, message) Result_T_
+error(message) Result_T_
}
```

**图示来源**
- [Result.java:6-28](file://backend/framework/src/main/java/com/scaffold/framework/Result.java#L6-L28)

**章节来源**
- [Result.java:6-28](file://backend/framework/src/main/java/com/scaffold/framework/Result.java#L6-L28)

### 全局异常处理机制
- 捕获规则
  - IllegalArgumentException：返回400，message为异常信息
  - ApiRequestException：返回400，message为异常消息，code为自定义错误码
  - RuntimeException：返回500，message为异常信息
- 处理流程
  - 控制器抛出异常 -> 全局处理器捕获 -> 构造ApiResponse -> 返回统一JSON

```mermaid
flowchart TD
Start(["进入控制器"]) --> Throw{"是否抛出异常?"}
Throw --> |否| ReturnOK["正常返回 ApiResponse.success(...)"]
Throw --> |是| Catch["全局异常处理器捕获"]
Catch --> Type{"异常类型"}
Type --> |IllegalArgumentException| Handle400["返回 400 + 错误消息"]
Type --> |ApiRequestException| Handle400Custom["返回 400 + 自定义错误码/消息"]
Type --> |RuntimeException| Handle500["返回 500 + 错误消息"]
Handle400 --> End(["结束"])
Handle400Custom --> End
Handle500 --> End
ReturnOK --> End
```

**图示来源**
- [GlobalExceptionHandler.java:14-31](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java#L14-L31)
- [ApiRequestException.java:6-23](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java#L6-L23)

**章节来源**
- [GlobalExceptionHandler.java:11-31](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java#L11-L31)
- [ApiRequestException.java:6-23](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java#L6-L23)

### 分页查询接口规范
- 请求参数
  - pageNo：页码，默认1
  - pageSize：每页条数，默认20
  - offset：由pageNo与pageSize计算得出，便于SQL层使用
- 响应结构
  - list：数据列表
  - total：总记录数
  - pageNo：当前页码
  - pageSize：每页条数
  - totalPages：总页数，按Math.ceil(total/pageSize)计算

```mermaid
classDiagram
class PageQuery {
+int pageNo
+int pageSize
+getOffset() int
}
class PageResult_T_ {
+T[] list
+long total
+int pageNo
+int pageSize
+getTotalPages() int
}
PageResult_T_ --> PageQuery : "基于分页参数构建"
```

**图示来源**
- [PageQuery.java:6-24](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java#L6-L24)
- [PageResult.java:8-29](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java#L8-L29)

**章节来源**
- [PageQuery.java:6-24](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java#L6-L24)
- [PageResult.java:8-29](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java#L8-L29)

### 基础实体 BaseEntity
- 通用字段
  - id：主键
  - createdAt：创建时间戳
  - updatedAt：更新时间戳
- 用途：作为领域实体的基类，统一审计字段

```mermaid
classDiagram
class BaseEntity {
+Long id
+Long createdAt
+Long updatedAt
}
```

**图示来源**
- [BaseEntity.java:6-18](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java#L6-L18)

**章节来源**
- [BaseEntity.java:6-18](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java#L6-L18)

### 前端HTTP拦截器与统一响应处理
- baseURL：/api，所有接口以/api开头
- 响应拦截器：若响应体包含code字段且code=200，则直接返回data；否则打印错误并拒绝Promise
- 错误处理：非200时抛出错误，便于上层统一catch处理

```mermaid
sequenceDiagram
participant UI as "页面组件"
participant HTTP as "http.ts"
participant API as "后端接口"
UI->>HTTP : "发起请求"
HTTP->>API : "GET/POST/PUT/DELETE /api/..."
API-->>HTTP : "返回 {code,message,data}"
HTTP->>HTTP : "判断 code==200 ? 解包data : 抛错"
HTTP-->>UI : "返回 data 或 抛出错误"
```

**图示来源**
- [http.ts:6-25](file://web/src/infra/http.ts#L6-L25)

**章节来源**
- [http.ts:6-25](file://web/src/infra/http.ts#L6-L25)

## 依赖关系分析
- 模块依赖
  - api模块依赖framework与domain，提供对外接口与统一响应/异常
  - framework模块提供通用Result封装
  - domain模块提供领域公共模型（分页、基础实体）
- 启动与配置
  - ScaffoldApplication启用组件扫描与Mapper扫描
  - application.yml配置服务端口、数据源与MyBatis驼峰映射

```mermaid
graph LR
API["api 模块"] --> FW["framework 模块"]
API --> DM["domain 模块"]
APP["ScaffoldApplication"] --> API
CFG["application.yml"] --> APP
```

**图示来源**
- [pom.xml:21-29](file://backend/pom.xml#L21-L29)
- [ScaffoldApplication.java:11-18](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java#L11-L18)
- [application.yml:3-15](file://backend/api/src/main/resources/application.yml#L3-L15)

**章节来源**
- [pom.xml:21-29](file://backend/pom.xml#L21-L29)
- [ScaffoldApplication.java:11-18](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java#L11-L18)
- [application.yml:3-15](file://backend/api/src/main/resources/application.yml#L3-L15)

## 性能考虑
- 分页查询：优先使用PageQuery与PageResult，避免全表加载；合理设置pageSize上限，防止过大分页导致内存压力。
- 数据库连接：通过application.yml配置连接池与超时参数（后续可扩展），确保高并发下的稳定性。
- 响应体大小：尽量只返回必要字段，减少网络传输开销。
- 缓存策略：对热点读接口可引入缓存层（后续扩展），降低数据库压力。

[本节为通用指导，不直接分析具体文件]

## 故障排查指南
- 常见错误分类
  - 参数校验失败：抛出IllegalArgumentException，返回400
  - 业务逻辑错误：抛出ApiRequestException，返回400并附带自定义错误码
  - 系统异常：抛出RuntimeException，返回500
- 排查步骤
  - 检查前端拦截器是否正确解包code=200的数据
  - 查看后端日志定位异常堆栈
  - 确认请求路径与方法是否符合REST规范
  - 验证分页参数是否在合理范围内

**章节来源**
- [GlobalExceptionHandler.java:14-31](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java#L14-L31)
- [ApiRequestException.java:6-23](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java#L6-L23)
- [http.ts:8-25](file://web/src/infra/http.ts#L8-L25)

## 结论
本项目已建立统一的API响应格式、全局异常处理与分页模型，前端具备统一的HTTP拦截器。尽管尚未实现具体业务控制器，但已为后续接口开发提供了清晰的契约与规范。建议后续在controller层遵循本规范实现RESTful接口，并确保异常与响应体符合统一约定。

[本节为总结性内容，不直接分析具体文件]

## 附录

### RESTful API设计规范
- HTTP方法
  - GET：查询资源
  - POST：新增资源
  - PUT：更新资源
  - DELETE：删除资源
- URL命名
  - 使用名词复数形式，如 /api/users
  - 层级清晰，避免动词出现在URL中
  - 查询参数用于过滤、排序、分页
- 状态码
  - 2xx：成功
  - 4xx：客户端错误（如参数错误、权限不足）
  - 5xx：服务端错误

[本节为通用规范，不直接分析具体文件]

### 统一响应体示例
- 成功响应
  - 结构：{ "code": 200, "message": "success", "data": {...} }
- 失败响应
  - 结构：{ "code": 400/500, "message": "错误描述", "data": null }

**章节来源**
- [ApiResponse.java:22-32](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java#L22-L32)
- [Result.java:20-23](file://backend/framework/src/main/java/com/scaffold/framework/Result.java#L20-L23)

### 分页接口示例
- 请求参数
  - pageNo=1&pageSize=20
- 响应结构
  - { "list": [...], "total": 100, "pageNo": 1, "pageSize": 20, "totalPages": 5 }

**章节来源**
- [PageQuery.java:6-24](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java#L6-L24)
- [PageResult.java:8-29](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java#L8-L29)

### 认证授权机制（预留）
- 建议采用JWT或Session进行身份认证
- 通过拦截器或过滤器统一鉴权
- 敏感接口需校验用户角色与权限

[本节为通用建议，不直接分析具体文件]

### 数据验证规则（预留）
- 使用JSR-303注解进行参数校验（@NotNull、@Size等）
- 自定义校验器处理复杂业务规则
- 校验失败统一抛出IllegalArgumentException或ApiRequestException

[本节为通用建议，不直接分析具体文件]

### API调试工具与测试方法
- 本地调试
  - 启动后端服务（默认端口8080）
  - 使用Postman/Apifox发送请求，验证响应体结构
- 前端联调
  - 启动前端开发服务器，访问/api接口
  - 检查浏览器控制台错误与Network面板
- 单元测试/集成测试
  - 使用JUnit/Mockito编写单元测试
  - 使用Failsafe插件执行集成测试（IT类）

**章节来源**
- [application.yml:3-15](file://backend/api/src/main/resources/application.yml#L3-L15)
- [pom.xml:70-82](file://backend/pom.xml#L70-L82)