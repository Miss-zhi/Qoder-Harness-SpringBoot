# Controller开发规范

<cite>
**本文引用的文件**   
- [ScaffoldApplication.java](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java)
- [application.yml](file://backend/api/src/main/resources/application.yml)
- [ApiResponse.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java)
- [ApiRequestException.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java)
- [GlobalExceptionHandler.java](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java)
- [Result.java](file://backend/framework/src/main/java/com/scaffold/framework/Result.java)
- [BaseEntity.java](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java)
- [PageQuery.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)
- [PageResult.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)
- [pom.xml](file://backend/pom.xml)
</cite>

## 目录
1. [引言](#引言)
2. [项目结构](#项目结构)
3. [核心组件](#核心组件)
4. [架构总览](#架构总览)
5. [详细组件分析](#详细组件分析)
6. [依赖分析](#依赖分析)
7. [性能考虑](#性能考虑)
8. [故障排查指南](#故障排查指南)
9. [结论](#结论)
10. [附录](#附录)

## 引言
本指南面向Spring Boot后端Controller层开发者，结合当前脚手架工程的结构与通用能力，系统阐述RESTful API设计原则、Controller开发模式、参数绑定与校验、统一响应与异常处理、分页模型使用，以及Controller与Service层的职责划分与调用方式。文档提供可落地的最佳实践与图示，帮助团队在现有工程基础上快速、规范地实现CRUD接口。

## 项目结构
本项目采用多模块分层架构：
- api模块：Web入口、控制器、全局异常处理、统一响应体等
- business模块：业务服务实现（待填充）
- domain模块：领域模型、基础实体、分页查询与结果封装
- framework模块：通用框架能力（如Result）
- 配置与启动：通过Spring Boot应用类扫描包路径，启用MyBatis映射扫描

```mermaid
graph TB
subgraph "API层"
A["ScaffoldApplication<br/>应用启动与组件扫描"]
B["GlobalExceptionHandler<br/>全局异常处理"]
C["ApiResponse<br/>统一响应体"]
end
subgraph "领域层"
D["BaseEntity<br/>基础实体"]
E["PageQuery / PageResult<br/>分页模型"]
end
subgraph "框架层"
F["Result<br/>通用结果封装"]
end
A --> B
A --> C
A --> D
A --> E
A --> F
```

图表来源 
- [ScaffoldApplication.java:11-14](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java#L11-L14)
- [GlobalExceptionHandler.java:11-31](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java#L11-L31)
- [ApiResponse.java:6-37](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java#L6-L37)
- [BaseEntity.java:6-18](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java#L6-L18)
- [PageQuery.java:6-24](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java#L6-L24)
- [PageResult.java:8-29](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java#L8-L29)
- [Result.java:6-28](file://backend/framework/src/main/java/com/scaffold/framework/Result.java#L6-L28)

章节来源
- [ScaffoldApplication.java:11-14](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java#L11-L14)
- [application.yml:3-15](file://backend/api/src/main/resources/application.yml#L3-L15)
- [pom.xml:21-29](file://backend/pom.xml#L21-L29)

## 核心组件
- 统一响应体 ApiResponse：用于对外返回标准JSON结构，包含code、message、data字段，并提供success/error静态工厂方法
- 全局异常处理器 GlobalExceptionHandler：集中捕获非法参数、自定义请求异常与运行时异常，并转换为统一响应
- 自定义异常 ApiRequestException：携带业务错误码与消息，便于上层抛出并在统一处理器中转换
- 领域基础实体 BaseEntity：为所有持久化实体提供id、创建时间、更新时间等公共字段
- 分页模型 PageQuery/PageResult：标准化分页入参与出参，支持偏移量计算与总页数推导
- 通用结果 Result：框架层通用封装，与ApiResponse分工明确（建议Controller层统一使用ApiResponse）

章节来源
- [ApiResponse.java:6-37](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java#L6-L37)
- [GlobalExceptionHandler.java:11-31](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java#L11-L31)
- [ApiRequestException.java:6-23](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java#L6-L23)
- [BaseEntity.java:6-18](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java#L6-L18)
- [PageQuery.java:6-24](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java#L6-L24)
- [PageResult.java:8-29](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java#L8-L29)
- [Result.java:6-28](file://backend/framework/src/main/java/com/scaffold/framework/Result.java#L6-L28)

## 架构总览
Controller作为HTTP入口，负责解析请求、参数校验、调用Service完成业务逻辑、组装统一响应。异常由全局处理器统一收敛，领域模型与分页对象贯穿请求与响应。

```mermaid
sequenceDiagram
participant Client as "客户端"
participant Controller as "Controller"
participant Service as "Service(业务层)"
participant Domain as "领域模型/分页"
participant Exception as "全局异常处理器"
participant Resp as "统一响应体"
Client->>Controller : "HTTP请求(GET/POST/PUT/DELETE)"
Controller->>Controller : "参数绑定与校验(@PathVariable/@RequestParam/@RequestBody)"
alt 参数校验失败
Controller->>Exception : "抛出IllegalArgumentException或自定义异常"
Exception-->>Client : "统一错误响应(ApiResponse)"
else 参数校验通过
Controller->>Service : "调用业务方法"
Service-->>Controller : "返回领域数据/分页结果"
Controller->>Resp : "封装为ApiResponse.success(data)"
Resp-->>Client : "HTTP 200 + 统一响应体"
end
```

图表来源 
- [GlobalExceptionHandler.java:11-31](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java#L11-L31)
- [ApiResponse.java:6-37](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java#L6-L37)
- [PageQuery.java:6-24](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java#L6-L24)
- [PageResult.java:8-29](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java#L8-L29)

## 详细组件分析

### RESTful API设计原则
- HTTP方法选择
  - GET：幂等、安全，用于查询资源列表或详情；参数通过@PathVariable或@RequestParam传递
  - POST：非幂等，用于新增资源；请求体通过@RequestBody接收
  - PUT：幂等，用于全量更新；请求体通过@RequestBody接收
  - DELETE：幂等，用于删除资源；标识通过@PathVariable传递
- URL路径设计规范
  - 使用名词复数表示资源集合，如/users、/orders
  - 层级不超过三层，避免动词出现在路径中
  - 使用小写英文字母、连字符分隔，避免下划线
  - 版本控制建议放在URL前缀或Header中
- 状态码使用
  - 2xx成功：200 OK、201 Created、204 No Content
  - 4xx客户端错误：400 Bad Request、404 Not Found
  - 5xx服务端错误：500 Internal Server Error
  - 业务错误码通过ApiResponse.code表达，HTTP状态码保持语义清晰

章节来源
- [ApiResponse.java:6-37](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java#L6-L37)
- [GlobalExceptionHandler.java:11-31](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java#L11-L31)

### Spring Boot Controller开发模式
- 注解使用
  - @RestController：声明REST控制器，自动序列化返回值
  - @RequestMapping/@GetMapping/@PostMapping/@PutMapping/@DeleteMapping：定义路由与方法
  - @PathVariable：路径变量绑定
  - @RequestParam：查询参数绑定，支持默认值与必填校验
  - @RequestBody：请求体绑定，配合JSR-303进行校验
- 参数校验
  - 使用JSR-303注解（如@NotNull、@Size、@Email）在DTO上声明规则
  - 在Controller方法参数前加@Valid或@Validated触发校验
  - 校验失败时由全局异常处理器统一返回错误信息
- 数据绑定与类型转换
  - Spring MVC自动将JSON字符串绑定到Java对象
  - 日期、枚举等类型可通过转换器或格式化器处理
  - 复杂嵌套对象需确保getter/setter或Lombok注解可用

章节来源
- [GlobalExceptionHandler.java:11-31](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java#L11-L31)
- [ApiResponse.java:6-37](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java#L6-L37)

### 完整CRUD操作示例（基于现有工程能力）
- GET /users/{id}：根据ID获取用户详情
  - 路径参数：@PathVariable Long id
  - 返回：ApiResponse<User>
- GET /users：分页查询用户列表
  - 查询参数：@RequestParam int pageNo, pageSize
  - 入参：PageQuery
  - 返回：ApiResponse<PageResult<User>>
- POST /users：新增用户
  - 请求体：@RequestBody UserCreateDTO
  - 校验：@Valid
  - 返回：ApiResponse<User>
- PUT /users/{id}：全量更新用户
  - 路径参数：@PathVariable Long id
  - 请求体：@RequestBody UserUpdateDTO
  - 返回：ApiResponse<User>
- DELETE /users/{id}：删除用户
  - 路径参数：@PathVariable Long id
  - 返回：ApiResponse<Void>

说明：以上为接口契约示例，实际实现需在Controller中注入对应Service并完成业务调用与响应封装。

章节来源
- [PageQuery.java:6-24](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java#L6-L24)
- [PageResult.java:8-29](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java#L8-L29)
- [ApiResponse.java:6-37](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java#L6-L37)

### 请求参数验证、数据绑定与类型转换
- 验证策略
  - DTO层使用JSR-303注解声明约束
  - Controller方法参数前添加@Valid触发校验
  - 校验失败抛出异常，由GlobalExceptionHandler统一处理
- 数据绑定
  - JSON→对象：@RequestBody自动反序列化
  - 表单/查询参数→对象：@ModelAttribute或逐个@RequestParam
- 类型转换
  - 内置类型自动转换（String→int/double/date等）
  - 自定义类型需提供Converter或Formatter

章节来源
- [GlobalExceptionHandler.java:11-31](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java#L11-L31)

### Controller与Service层职责划分与调用方式
- Controller职责
  - 接收HTTP请求，解析参数，执行输入校验
  - 调用Service完成业务编排
  - 组装统一响应体ApiResponse
  - 不直接访问数据库或外部系统
- Service职责
  - 封装业务逻辑，事务边界管理
  - 调用Mapper/Repository进行数据访问
  - 返回领域对象或DTO给Controller
- 调用方式
  - Controller通过依赖注入@Service实例
  - 方法签名以领域对象或DTO为入参/出参
  - 异常在Service中抛出，Controller无需捕获

章节来源
- [ScaffoldApplication.java:11-14](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java#L11-L14)
- [ApiResponse.java:6-37](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java#L6-L37)

### 分页模型使用流程
```mermaid
flowchart TD
Start(["进入分页接口"]) --> BindParam["绑定分页参数<br/>pageNo, pageSize"]
BindParam --> Validate{"参数合法?"}
Validate --> |否| ThrowError["抛出参数异常<br/>GlobalExceptionHandler处理"]
Validate --> |是| BuildQuery["构建PageQuery"]
BuildQuery --> CallService["调用Service分页查询"]
CallService --> BuildResult["构造PageResult"]
BuildResult --> WrapResp["封装ApiResponse.success(PageResult)"]
WrapResp --> End(["返回响应"])
```

图表来源 
- [PageQuery.java:6-24](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java#L6-L24)
- [PageResult.java:8-29](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java#L8-L29)
- [GlobalExceptionHandler.java:11-31](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java#L11-L31)
- [ApiResponse.java:6-37](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java#L6-L37)

## 依赖分析
- 模块依赖
  - api模块依赖framework与domain，用于统一响应与领域模型
  - business模块承载业务实现，被api模块调用
  - domain模块提供基础实体与分页模型
  - framework模块提供通用Result
- 启动与扫描
  - ScaffoldApplication通过@ComponentScan扫描api、business、domain包
  - MyBatis通过@MapperScan扫描mapper接口

```mermaid
graph LR
API["api模块"] --> FW["framework模块"]
API --> DOM["domain模块"]
API --> BUS["business模块"]
DOM --> FW
BUS --> DOM
```

图表来源 
- [pom.xml:21-29](file://backend/pom.xml#L21-L29)
- [ScaffoldApplication.java:11-14](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java#L11-L14)

章节来源
- [pom.xml:21-29](file://backend/pom.xml#L21-L29)
- [ScaffoldApplication.java:11-14](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java#L11-L14)

## 性能考虑
- 合理使用分页：避免一次性加载大量数据，使用PageQuery限制pageSize上限
- 减少N+1查询：在Service层使用批量查询或关联查询优化
- 缓存热点数据：对读多写少的资源引入缓存（如Redis）
- 异步处理：耗时任务（如邮件发送、报表生成）采用异步或消息队列
- 连接池与SQL优化：合理配置数据库连接池，避免慢查询

[本节为通用指导，不直接分析具体文件]

## 故障排查指南
- 常见异常与处理
  - IllegalArgumentException：参数非法，返回400与错误消息
  - ApiRequestException：业务校验失败，返回自定义错误码与消息
  - RuntimeException：未预期错误，返回500与错误消息
- 定位步骤
  - 检查Controller参数绑定是否正确（@PathVariable/@RequestParam/@RequestBody）
  - 检查DTO校验注解是否生效（@Valid）
  - 查看GlobalExceptionHandler日志与返回体
  - 确认Service抛出的异常类型是否符合预期
- 调试建议
  - 开启Spring日志级别DEBUG观察请求处理链路
  - 使用Postman或前端控制台查看响应体结构

章节来源
- [GlobalExceptionHandler.java:11-31](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java#L11-L31)
- [ApiRequestException.java:6-23](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java#L6-L23)
- [ApiResponse.java:6-37](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java#L6-L37)

## 结论
通过统一的响应体、全局异常处理与标准化的分页模型，本项目为Controller层提供了清晰的开发范式。遵循RESTful设计原则与注解使用规范，可在保证一致性的同时提升可维护性与扩展性。建议在后续迭代中完善DTO与校验规则，强化Service层业务封装，确保Controller仅承担请求适配与响应组装职责。

[本节为总结性内容，不直接分析具体文件]

## 附录
- 配置要点
  - 服务器端口与数据库连接通过application.yml配置
  - MyBatis开启下划线转驼峰映射
- 启动类
  - 通过@ComponentScan与@MapperScan完成包扫描与Mapper注册

章节来源
- [application.yml:3-15](file://backend/api/src/main/resources/application.yml#L3-L15)
- [ScaffoldApplication.java:11-14](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java#L11-L14)