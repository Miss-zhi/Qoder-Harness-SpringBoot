# API接口开发

<cite>
**本文引用的文件**   
- [backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java)
- [backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java)
- [backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java)
- [backend/framework/src/main/java/com/scaffold/framework/Result.java](file://backend/framework/src/main/java/com/scaffold/framework/Result.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java)
- [backend/api/src/main/resources/application.yml](file://backend/api/src/main/resources/application.yml)
- [backend/pom.xml](file://backend/pom.xml)
- [README.md](file://README.md)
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
本指南面向后端开发者，提供一套可落地的RESTful API开发规范与最佳实践。内容涵盖：
- RESTful API设计规范、URL路径约定、HTTP状态码使用
- Controller层开发模式、请求参数绑定、表单验证注解使用
- 全局异常处理机制、统一错误响应格式、日志记录策略
- 接口文档生成、Swagger集成、API测试方法
- 完整CRUD接口开发示例与最佳实践
- 安全考虑与性能优化建议

本仓库采用分层架构（api / business / domain / framework），通过统一的响应封装与全局异常处理，确保接口风格一致、错误信息清晰、可观测性强。

## 项目结构
后端采用多模块Maven工程，关键目录职责如下：
- api：对外暴露的Web接口层，包含控制器、统一响应体、全局异常处理器、应用配置等
- business：业务服务实现层（当前为空模板）
- domain：领域模型与通用分页、基础实体等
- framework：框架通用能力（如统一结果对象）

```mermaid
graph TB
subgraph "API层"
A["Controller<br/>com.scaffold.api.controller"]
B["统一响应体<br/>ApiResponse.java"]
C["全局异常处理<br/>GlobalExceptionHandler.java"]
D["应用配置<br/>application.yml"]
end
subgraph "领域层"
E["基础实体<br/>BaseEntity.java"]
F["分页查询<br/>PageQuery.java"]
G["分页结果<br/>PageResult.java"]
end
subgraph "框架层"
H["统一结果对象<br/>Result.java"]
end
A --> B
A --> C
A --> E
A --> F
A --> G
A --> H
A --> D
```

图表来源
- [backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java)
- [backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)
- [backend/framework/src/main/java/com/scaffold/framework/Result.java](file://backend/framework/src/main/java/com/scaffold/framework/Result.java)
- [backend/api/src/main/resources/application.yml](file://backend/api/src/main/resources/application.yml)

章节来源
- [backend/pom.xml](file://backend/pom.xml)
- [README.md](file://README.md)

## 核心组件
- 统一响应体
  - 用于标准化所有接口的返回结构，包括成功数据与错误信息的统一包装，便于前端解析与展示。
  - 参考路径：[统一响应体定义](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java)

- 全局异常处理
  - 集中捕获并转换异常为统一错误响应，避免将堆栈直接暴露给客户端，提升安全性与一致性。
  - 参考路径：[全局异常处理器](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java)

- 请求异常类型
  - 用于表达“请求参数不合法”或“业务校验失败”等场景，配合全局异常处理器输出友好错误信息。
  - 参考路径：[请求异常类型](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java)

- 框架统一结果对象
  - 在框架层提供通用的结果封装，供各层复用，保证跨模块的一致性。
  - 参考路径：[统一结果对象](file://backend/framework/src/main/java/com/scaffold/framework/Result.java)

- 领域通用模型
  - 基础实体：提供公共字段（如创建时间、更新时间等）
  - 分页查询：统一分页入参（页码、每页大小、排序等）
  - 分页结果：统一分页出参（总数、列表、页码信息等）
  - 参考路径：
    - [基础实体](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java)
    - [分页查询](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)
    - [分页结果](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)

章节来源
- [backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java)
- [backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java)
- [backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java)
- [backend/framework/src/main/java/com/scaffold/framework/Result.java](file://backend/framework/src/main/java/com/scaffold/framework/Result.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)

## 架构总览
整体遵循分层架构：
- API层：负责接收请求、参数校验、调用业务层、组装统一响应
- 业务层：承载具体业务逻辑（当前为模板）
- 领域层：提供通用模型与领域概念
- 框架层：提供通用工具与结果封装

```mermaid
sequenceDiagram
participant Client as "客户端"
participant Controller as "Controller"
participant Service as "Service(业务层)"
participant Domain as "Domain(领域模型)"
participant Framework as "Framework(统一结果)"
participant GlobalEx as "全局异常处理"
Client->>Controller : "发起HTTP请求"
Controller->>Controller : "参数校验/绑定"
Controller->>Service : "调用业务方法"
Service->>Domain : "使用领域模型/分页模型"
Service-->>Controller : "返回业务结果"
Controller->>Framework : "封装统一结果"
Controller-->>Client : "返回统一响应"
Note over GlobalEx,Client : "发生异常时由全局异常处理转换为统一错误响应"
```

图表来源
- [backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java)
- [backend/framework/src/main/java/com/scaffold/framework/Result.java](file://backend/framework/src/main/java/com/scaffold/framework/Result.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)

## 详细组件分析

### 统一响应体与错误响应
- 设计目标
  - 所有接口返回结构一致，便于前端统一处理
  - 错误信息结构化，包含错误码、消息、可选详情
- 关键要点
  - 成功响应：包含数据载荷与元信息
  - 错误响应：由全局异常处理器统一转换，避免泄露内部细节
- 参考路径
  - [统一响应体定义](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java)
  - [全局异常处理器](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java)
  - [请求异常类型](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java)

```mermaid
classDiagram
class ApiResponse {
+ "code : 状态码"
+ "message : 消息"
+ "data : 数据"
+ "timestamp : 时间戳"
}
class ApiRequestException {
+ "code : 错误码"
+ "message : 错误消息"
}
class GlobalExceptionHandler {
+ "handleRequestException(e)"
+ "handleGenericException(e)"
}
class Result {
+ "success(data)"
+ "error(code, message)"
}
ApiResponse <.. GlobalExceptionHandler : "构造错误响应"
ApiRequestException --> GlobalExceptionHandler : "被捕获"
Result ..> ApiResponse : "可互相转换"
```

图表来源
- [backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java)
- [backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java)
- [backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java)
- [backend/framework/src/main/java/com/scaffold/framework/Result.java](file://backend/framework/src/main/java/com/scaffold/framework/Result.java)

章节来源
- [backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java)
- [backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java)
- [backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java)
- [backend/framework/src/main/java/com/scaffold/framework/Result.java](file://backend/framework/src/main/java/com/scaffold/framework/Result.java)

### 分页与基础实体
- 基础实体
  - 提供公共字段（如创建时间、更新时间、是否删除等），减少重复代码
  - 参考路径：[基础实体](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java)
- 分页查询
  - 统一分页入参（页码、每页大小、排序字段等），便于Controller与Service复用
  - 参考路径：[分页查询](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)
- 分页结果
  - 统一分页出参（总数、列表、页码信息等），便于前端渲染
  - 参考路径：[分页结果](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)

```mermaid
classDiagram
class BaseEntity {
+ "id : 主键"
+ "createTime : 创建时间"
+ "updateTime : 更新时间"
+ "deleted : 是否删除"
}
class PageQuery {
+ "pageNum : 页码"
+ "pageSize : 每页大小"
+ "orderBy : 排序字段"
+ "asc : 升序/降序"
}
class PageResult~T~ {
+ "total : 总数"
+ "list : 列表"
+ "pageNum : 页码"
+ "pageSize : 每页大小"
}
PageResult --> T : "泛型承载数据"
```

图表来源
- [backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)

章节来源
- [backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)

### 全局异常处理流程
- 设计目标
  - 集中处理异常，统一错误响应格式
  - 区分“请求异常”和“系统异常”，分别给出友好提示与降级策略
- 关键流程
  - 捕获请求异常：返回明确的错误码与消息
  - 捕获其他异常：记录日志并返回通用错误响应
- 参考路径
  - [全局异常处理器](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java)
  - [请求异常类型](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java)

```mermaid
flowchart TD
Start(["进入Controller"]) --> Validate["参数校验/业务校验"]
Validate --> Valid{"校验通过?"}
Valid --> |否| ThrowReqEx["抛出请求异常"]
Valid --> |是| CallService["调用Service"]
CallService --> Success{"执行成功?"}
Success --> |是| BuildResp["构建统一响应"]
Success --> |否| HandleErr["记录日志并返回错误响应"]
ThrowReqEx --> CatchEx["全局异常处理器捕获"]
CatchEx --> BuildErrResp["构造错误响应"]
BuildResp --> End(["返回响应"])
BuildErrResp --> End
HandleErr --> End
```

图表来源
- [backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java)
- [backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java)

章节来源
- [backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java)
- [backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java)

### 配置与环境
- 应用配置
  - 端口、上下文路径、日志级别、数据库连接等
  - 参考路径：[应用配置](file://backend/api/src/main/resources/application.yml)

章节来源
- [backend/api/src/main/resources/application.yml](file://backend/api/src/main/resources/application.yml)

## 依赖分析
- 模块依赖关系
  - api依赖framework与domain，提供对外接口与统一响应
  - business为业务实现层（当前为空模板）
  - domain提供通用领域模型
  - framework提供通用结果对象
- 参考路径
  - [后端聚合POM](file://backend/pom.xml)

```mermaid
graph LR
API["api模块"] --> FRAMEWORK["framework模块"]
API --> DOMAIN["domain模块"]
BUSINESS["business模块"] --> DOMAIN
BUSINESS --> FRAMEWORK
```

图表来源
- [backend/pom.xml](file://backend/pom.xml)

章节来源
- [backend/pom.xml](file://backend/pom.xml)

## 性能考虑
- 分页查询
  - 使用统一的PageQuery与PageResult，避免全量加载，降低内存与网络开销
  - 合理设置默认分页大小，限制最大分页大小
- 数据库访问
  - 按需选择字段，避免SELECT *；合理使用索引与覆盖索引
  - 批量操作优先于循环单条更新
- 缓存策略
  - 热点数据引入缓存（如Redis），注意缓存穿透、击穿、雪崩防护
- 序列化与反序列化
  - 控制JSON字段数量，避免传输冗余数据
- 并发与线程池
  - 对耗时任务异步化，合理配置线程池大小与队列容量
- 监控与告警
  - 接入APM与日志采集，关注慢接口与错误率

## 故障排查指南
- 统一错误响应
  - 检查全局异常处理器是否正确捕获并转换异常
  - 确认错误码与消息是否符合约定，避免泄露敏感信息
- 日志记录
  - 关键路径添加必要日志（入参、出参、耗时、异常堆栈）
  - 使用结构化日志，便于检索与分析
- 常见问题定位
  - 参数校验失败：检查校验注解与错误映射
  - 空指针或NPE：检查上游返回值是否为空
  - 数据库异常：检查SQL与索引，查看慢查询日志
- 参考路径
  - [全局异常处理器](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java)
  - [请求异常类型](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java)

章节来源
- [backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java)
- [backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java)

## 结论
通过统一的响应体、全局异常处理与领域通用模型，本项目提供了稳定一致的API开发基线。结合分页、日志与监控，可有效提升接口质量与可维护性。建议在后续迭代中逐步完善业务层与测试用例，形成闭环。

## 附录

### RESTful API设计规范
- URL路径约定
  - 资源名词复数形式，如 /users、/orders
  - 层级不超过三层，避免深层嵌套
  - 使用小写字母与连字符分隔
- HTTP方法与语义
  - GET：查询资源（幂等）
  - POST：新增资源
  - PUT：全量更新资源（幂等）
  - PATCH：部分更新资源
  - DELETE：删除资源（幂等）
- 查询参数
  - 使用标准查询参数，如 ?page=1&size=20&sort=createTime,desc
- 状态码使用
  - 2xx：成功
  - 4xx：客户端错误（参数错误、权限不足）
  - 5xx：服务端错误（系统异常、超时）
- 版本管理
  - 在URL或Header中携带版本号，如 /v1/users

### Controller层开发模式
- 职责边界
  - 仅负责参数绑定、校验、调用Service、组装响应
  - 不包含业务逻辑
- 参数绑定
  - @RequestParam：简单参数
  - @RequestBody：复杂对象
  - @PathVariable：路径变量
  - @RequestHeader：请求头
- 表单验证注解
  - @NotNull、@NotBlank、@Size、@Email、@Pattern等
- 统一响应
  - 使用统一响应体封装成功与错误信息
- 参考路径
  - [统一响应体定义](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java)
  - [全局异常处理器](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java)

### 全局异常处理机制
- 分类处理
  - 请求异常：参数校验失败、业务规则不满足
  - 系统异常：未知异常、第三方调用失败
- 错误响应格式
  - 包含错误码、消息、时间戳、可选详情
- 日志策略
  - 记录请求ID、入参摘要、耗时、异常堆栈
- 参考路径
  - [全局异常处理器](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java)
  - [请求异常类型](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java)

### 接口文档生成与Swagger集成
- 集成步骤
  - 引入Swagger依赖（springdoc-openapi或swagger-ui）
  - 启用注解扫描与UI访问路径
  - 在Controller与方法上添加注解描述
- 文档内容
  - 接口说明、参数说明、返回结构、示例
- 测试联动
  - 基于文档生成Mock数据与自动化测试用例

### API测试方法
- 单元测试
  - 针对Controller进行Mock测试，验证参数校验与响应结构
- 集成测试
  - 启动容器，端到端验证接口行为
- 契约测试
  - 前后端基于OpenAPI契约进行联调与回归
- 性能测试
  - 使用压测工具评估QPS、延迟与资源占用

### CRUD接口开发示例与最佳实践
- 资源建模
  - 使用领域模型与基础实体，明确字段与约束
- 分页查询
  - 使用PageQuery与PageResult，避免全量加载
- 事务边界
  - 在Service层声明事务，保证一致性
- 幂等性
  - 对写操作设计幂等策略（唯一键、去重表、幂等令牌）
- 审计与软删除
  - 使用基础实体的审计字段，支持软删除
- 参考路径
  - [基础实体](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java)
  - [分页查询](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)
  - [分页结果](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)

### 安全考虑
- 认证与授权
  - 使用JWT或OAuth2进行身份认证与权限控制
- 输入校验
  - 严格校验所有输入，防止注入与越权
- 敏感信息保护
  - 脱敏输出，禁止在日志中打印敏感数据
- 速率限制
  - 对高频接口实施限流与熔断
- 安全头
  - 设置CSP、HSTS、X-Frame-Options等

### 性能优化建议
- 数据库
  - 索引优化、分库分表、读写分离
- 缓存
  - 多级缓存（本地+分布式）、缓存预热与失效策略
- 异步化
  - 非关键路径异步处理，提升吞吐
- 连接池
  - 合理配置数据库与HTTP连接池大小
- 监控
  - 接入APM、日志采集与告警