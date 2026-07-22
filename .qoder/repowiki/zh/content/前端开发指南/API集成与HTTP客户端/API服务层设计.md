# API服务层设计

<cite>
**本文引用的文件**   
- [backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java)
- [backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java)
- [backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)
- [backend/framework/src/main/java/com/scaffold/framework/Result.java](file://backend/framework/src/main/java/com/scaffold/framework/Result.java)
- [web/src/infra/http.ts](file://web/src/infra/http.ts)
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
本文件围绕API服务层的设计与实现，系统阐述服务模块划分、接口组织方式、依赖管理策略，并结合现有代码中的通用响应体、分页模型、全局异常处理以及前端HTTP封装，给出面向RESTful的完整实践示例。文档同时覆盖异步操作处理、Promise链式调用与async/await最佳实践，帮助读者在前后端协同场景下构建高内聚、低耦合的服务层。

## 项目结构
后端采用分层与模块化组织：
- api层：对外暴露REST接口，统一请求/响应结构与异常处理
- domain层：领域通用模型（如分页查询与结果）
- framework层：框架级通用类型（如统一返回体）
- web层：前端基础设施（HTTP客户端封装）

```mermaid
graph TB
subgraph "后端"
A["api 层<br/>控制器/异常/响应"] --> B["domain 层<br/>PageQuery/PageResult"]
A --> C["framework 层<br/>Result"]
D["business 层<br/>业务实现(预留)"] --> B
E["mapper/DO 层<br/>数据访问(预留)"] --> B
end
subgraph "前端"
F["web/infra/http.ts<br/>HTTP封装"]
end
F --> A
```

图表来源
- [backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)
- [backend/framework/src/main/java/com/scaffold/framework/Result.java](file://backend/framework/src/main/java/com/scaffold/framework/Result.java)
- [web/src/infra/http.ts](file://web/src/infra/http.ts)

章节来源
- [backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)
- [backend/framework/src/main/java/com/scaffold/framework/Result.java](file://backend/framework/src/main/java/com/scaffold/framework/Result.java)
- [web/src/infra/http.ts](file://web/src/infra/http.ts)

## 核心组件
本节聚焦API服务层的通用能力与契约，包括统一响应体、分页模型、异常体系与全局处理器，并说明它们如何支撑服务工厂模式与单例模式的落地。

- 统一响应体
  - 作用：为所有API提供一致的返回结构，便于前端解析与错误处理
  - 关键要素：状态码、消息、数据载荷
  - 参考路径：[统一响应体定义](file://backend/framework/src/main/java/com/scaffold/framework/Result.java)

- 分页模型
  - PageQuery：承载页码、每页大小、排序等查询条件
  - PageResult：封装分页数据集合与元信息（总数、页码等）
  - 参考路径：
    - [分页查询参数](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)
    - [分页结果封装](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)

- 异常与全局处理
  - ApiRequestException：业务或校验异常的载体
  - GlobalExceptionHandler：集中捕获异常，转换为统一响应体
  - 参考路径：
    - [请求异常定义](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java)
    - [全局异常处理器](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java)

- 服务层组织建议
  - 按领域划分Service接口与实现（如UserService、OrderService）
  - 使用工厂模式创建服务实例（可结合容器或自定义工厂），避免散点new
  - 对无状态服务采用单例（默认），有状态服务通过上下文隔离

章节来源
- [backend/framework/src/main/java/com/scaffold/framework/Result.java](file://backend/framework/src/main/java/com/scaffold/framework/Result.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)
- [backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java)
- [backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java)

## 架构总览
下图展示从前端到后端的典型请求链路，体现服务层在其中的职责边界与协作关系。

```mermaid
sequenceDiagram
participant FE as "前端 http.ts"
participant API as "API 控制器"
participant SVC as "业务服务(Service)"
participant DAO as "数据访问(Mapper/Repository)"
participant DB as "数据库"
FE->>API : "发起 REST 请求"
API->>SVC : "调用服务方法"
SVC->>DAO : "执行数据操作"
DAO->>DB : "读写数据"
DB-->>DAO : "返回结果"
DAO-->>SVC : "领域对象/DTO"
SVC-->>API : "业务结果"
API-->>FE : "统一响应体 Result"
```

图表来源
- [web/src/infra/http.ts](file://web/src/infra/http.ts)
- [backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java)
- [backend/framework/src/main/java/com/scaffold/framework/Result.java](file://backend/framework/src/main/java/com/scaffold/framework/Result.java)

## 详细组件分析

### 统一响应体与异常处理
- 统一响应体
  - 用于包装成功/失败的数据，包含状态码、消息与数据字段
  - 参考路径：[统一响应体定义](file://backend/framework/src/main/java/com/scaffold/framework/Result.java)

- 请求异常
  - 用于表达参数校验失败、业务规则不满足等场景
  - 参考路径：[请求异常定义](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java)

- 全局异常处理器
  - 拦截未处理异常，将异常信息映射为统一响应体
  - 参考路径：[全局异常处理器](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java)

```mermaid
classDiagram
class Result {
+ "状态码"
+ "消息"
+ "数据"
}
class ApiRequestException {
+ "错误码"
+ "错误消息"
}
class GlobalExceptionHandler {
+ "处理异常"
+ "返回统一响应"
}
GlobalExceptionHandler --> Result : "构造响应"
GlobalExceptionHandler --> ApiRequestException : "捕获异常"
```

图表来源
- [backend/framework/src/main/java/com/scaffold/framework/Result.java](file://backend/framework/src/main/java/com/scaffold/framework/Result.java)
- [backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java)
- [backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java)

章节来源
- [backend/framework/src/main/java/com/scaffold/framework/Result.java](file://backend/framework/src/main/java/com/scaffold/framework/Result.java)
- [backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java)
- [backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java)

### 分页查询与结果封装
- 分页查询参数
  - 包含当前页、每页条数、排序字段等
  - 参考路径：[分页查询参数](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)

- 分页结果
  - 包含数据列表、总数、页码等元信息
  - 参考路径：[分页结果封装](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)

```mermaid
classDiagram
class PageQuery {
+ "当前页"
+ "每页大小"
+ "排序字段"
}
class PageResult {
+ "数据列表"
+ "总数"
+ "页码"
+ "每页大小"
}
PageResult --> PageQuery : "由查询生成"
```

图表来源
- [backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)

章节来源
- [backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)

### 前端HTTP封装与异步最佳实践
- HTTP封装职责
  - 统一请求头、基础URL、超时配置
  - 统一响应解包与错误提示
  - 支持GET/POST/PUT/DELETE及文件上传下载
  - 参考路径：[前端HTTP封装](file://web/src/infra/http.ts)

- 异步处理建议
  - Promise链式调用：适合简单串行流程
  - async/await：可读性更强，推荐用于复杂逻辑
  - 错误处理：在顶层统一捕获并转换为用户友好提示
  - 取消与重试：结合AbortController与指数退避策略

```mermaid
flowchart TD
Start(["发起请求"]) --> BuildReq["构建请求参数/头"]
BuildReq --> SendReq["发送HTTP请求"]
SendReq --> Resp{"响应成功?"}
Resp --> |是| Unpack["解包统一响应体"]
Resp --> |否| HandleErr["统一错误处理"]
Unpack --> ReturnData["返回数据给调用方"]
HandleErr --> ShowMsg["显示错误提示"]
ReturnData --> End(["结束"])
ShowMsg --> End
```

图表来源
- [web/src/infra/http.ts](file://web/src/infra/http.ts)

章节来源
- [web/src/infra/http.ts](file://web/src/infra/http.ts)

### 服务工厂模式与单例模式在服务层的应用
- 服务工厂模式
  - 目的：集中管理服务实例的创建与装配，降低耦合
  - 适用：多实现切换、按需懒加载、测试替换
  - 建议：在api层或服务装配层提供工厂方法，返回具体Service实现

- 单例模式
  - 无状态服务：默认单例，提升性能与资源复用
  - 有状态服务：避免共享可变状态，必要时使用线程安全或上下文隔离

- 组合示意
```mermaid
classDiagram
class ServiceFactory {
+ "getService(name)"
}
class UserService {
+ "list(pageQuery)"
+ "create(user)"
}
class OrderService {
+ "list(pageQuery)"
+ "pay(orderId)"
}
ServiceFactory --> UserService : "创建/获取"
ServiceFactory --> OrderService : "创建/获取"
```

[此图为概念示意，无需源码对应]

## 依赖分析
- 后端依赖方向
  - api层依赖framework与domain
  - business层依赖domain与mapper
  - domain层保持最小依赖，仅包含领域通用模型
- 前端依赖
  - web层通过http.ts与后端api交互

```mermaid
graph LR
FE["web/infra/http.ts"] --> API["api 层"]
API --> FW["framework/Result"]
API --> DOM["domain/PageQuery, PageResult"]
BUS["business 层"] --> DOM
MAP["mapper/DO 层"] --> DOM
```

图表来源
- [web/src/infra/http.ts](file://web/src/infra/http.ts)
- [backend/framework/src/main/java/com/scaffold/framework/Result.java](file://backend/framework/src/main/java/com/scaffold/framework/Result.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)

章节来源
- [web/src/infra/http.ts](file://web/src/infra/http.ts)
- [backend/framework/src/main/java/com/scaffold/framework/Result.java](file://backend/framework/src/main/java/com/scaffold/framework/Result.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)

## 性能考虑
- 分页与限流
  - 合理设置每页大小上限，避免一次性拉取过多数据
  - 对热点接口增加缓存与限流保护
- 连接池与超时
  - 数据库连接池、HTTP客户端连接池需根据负载调优
  - 合理设置超时与重试策略，避免雪崩
- 序列化与传输
  - 减少不必要字段，启用压缩
  - 大文件采用分片上传与断点续传

[本节为通用指导，不涉及具体文件]

## 故障排查指南
- 统一异常定位
  - 查看全局异常处理器是否将异常正确映射为统一响应体
  - 参考路径：[全局异常处理器](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java)
- 请求问题排查
  - 检查前端HTTP封装的请求头、基础URL、错误提示逻辑
  - 参考路径：[前端HTTP封装](file://web/src/infra/http.ts)
- 分页问题排查
  - 确认PageQuery参数是否正确传递
  - 验证PageResult数据结构是否符合前端预期
  - 参考路径：
    - [分页查询参数](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)
    - [分页结果封装](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)

章节来源
- [backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java)
- [web/src/infra/http.ts](file://web/src/infra/http.ts)
- [backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)

## 结论
通过统一的响应体与异常处理、清晰的分层与模块化组织、以及规范的分页模型，API服务层具备良好的可扩展性与可维护性。结合服务工厂与单例模式，可在保证性能的同时简化依赖管理。前端HTTP封装与异步最佳实践进一步提升了端到端的一致性与健壮性。

[本节为总结，不涉及具体文件]

## 附录
- RESTful接口组织建议
  - 资源命名：名词复数形式，层级清晰
  - 动作语义：GET/POST/PUT/DELETE对应查询/新增/更新/删除
  - 版本控制：通过URL或Header进行版本管理
- 常见场景示例（以路径引用代替代码）
  - 列表分页查询：参考[分页查询参数](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)、[分页结果封装](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)
  - 文件上传：在前端HTTP封装中配置multipart/form-data，后端接收MultipartFile并持久化
  - 文件下载：后端返回流式响应，前端处理二进制数据并触发下载
  - 异步任务：使用消息队列或异步线程池，返回任务ID供前端轮询状态
- 异步最佳实践清单
  - 优先使用async/await提升可读性
  - 明确错误边界，统一捕获与提示
  - 合理使用并发与限流，避免过载
  - 对长耗时操作引入取消与进度反馈

[本节为补充说明，不涉及具体文件]