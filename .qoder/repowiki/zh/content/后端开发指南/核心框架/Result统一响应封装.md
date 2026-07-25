# Result统一响应封装

<cite>
**本文引用的文件**   
- [Result.java](file://backend/framework/src/main/java/com/scaffold/framework/Result.java)
- [ApiResponse.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java)
- [GlobalExceptionHandler.java](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java)
- [ApiRequestException.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java)
- [PageResult.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)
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
本文件围绕后端框架中的统一响应封装进行系统化说明，重点解析 Result<T> 泛型类的设计与实现，包括成功与失败状态码、静态工厂方法的使用方式、参数与返回值语义、以及在不同场景下的最佳实践。同时结合全局异常处理器与 API 请求异常，给出在 Controller 层使用统一响应封装的完整模式与示例路径，帮助开发者快速落地一致的 HTTP 响应规范。

## 项目结构
- framework 模块提供通用基础类型，包含 Result<T> 作为统一的业务响应封装。
- api 模块定义对外接口契约与异常处理，包含 ApiResponse 与全局异常处理器 GlobalExceptionHandler，以及 ApiRequestException 用于业务侧抛出带错误码的异常。
- domain 模块提供领域通用模型，如 PageResult<T> 用于分页数据返回。

```mermaid
graph TB
subgraph "框架层"
R["Result<T>"]
end
subgraph "API层"
A["ApiResponse<T>"]
G["GlobalExceptionHandler"]
E["ApiRequestException"]
end
subgraph "领域层"
P["PageResult<T>"]
end
R --> |"被Controller/Service使用"| A
G --> |"统一捕获并返回"| A
E --> |"业务抛错携带code/message"| G
P --> |"分页数据"| A
```

图表来源
- [Result.java:1-28](file://backend/framework/src/main/java/com/scaffold/framework/Result.java#L1-L28)
- [ApiResponse.java:1-37](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java#L1-L37)
- [GlobalExceptionHandler.java:1-31](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java#L1-L31)
- [ApiRequestException.java:1-23](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java#L1-L23)
- [PageResult.java:1-29](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java#L1-L29)

章节来源
- [Result.java:1-28](file://backend/framework/src/main/java/com/scaffold/framework/Result.java#L1-L28)
- [ApiResponse.java:1-37](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java#L1-L37)
- [GlobalExceptionHandler.java:1-31](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java#L1-L31)
- [ApiRequestException.java:1-23](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java#L1-L23)
- [PageResult.java:1-29](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java#L1-L29)

## 核心组件
- Result<T>：统一业务响应封装，提供成功/失败两种状态的静态工厂方法，便于在 Service/Controller 中快速构造标准响应体。
- ApiResponse<T>：面向HTTP接口的响应封装，与全局异常处理器配合，确保所有异常都能以统一格式返回。
- GlobalExceptionHandler：集中处理非法参数、自定义业务异常和运行时异常，统一转换为 ApiResponse。
- ApiRequestException：业务层抛出的带错误码与消息的异常，便于上层统一捕获并映射为 ApiResponse。
- PageResult<T>：分页结果封装，常作为 Result<T>.data 的数据载体。

章节来源
- [Result.java:1-28](file://backend/framework/src/main/java/com/scaffold/framework/Result.java#L1-L28)
- [ApiResponse.java:1-37](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java#L1-L37)
- [GlobalExceptionHandler.java:1-31](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java#L1-L31)
- [ApiRequestException.java:1-23](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java#L1-L23)
- [PageResult.java:1-29](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java#L1-L29)

## 架构总览
下图展示了从 Controller 到异常处理的完整调用链，以及如何通过统一响应封装保证前后端交互的一致性。

```mermaid
sequenceDiagram
participant Client as "客户端"
participant Controller as "Controller"
participant Service as "Service"
participant ExceptionHandler as "GlobalExceptionHandler"
participant Response as "ApiResponse/Result"
Client->>Controller : "发起HTTP请求"
Controller->>Service : "执行业务逻辑"
Service-->>Controller : "返回Result或抛出异常"
alt "正常返回"
Controller-->>Client : "统一响应体(含code/message/data)"
else "发生异常"
Controller->>ExceptionHandler : "抛出异常"
ExceptionHandler-->>Client : "统一错误响应体"
end
```

图表来源
- [GlobalExceptionHandler.java:1-31](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java#L1-L31)
- [ApiResponse.java:1-37](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java#L1-L37)
- [ApiRequestException.java:1-23](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java#L1-L23)

## 详细组件分析

### Result<T> 设计与实现
- 设计理念
  - 通过泛型 T 承载任意业务数据，保持响应体的通用性。
  - 使用静态工厂方法 success()/error() 简化构造过程，避免样板代码。
  - 内置成功与失败状态码常量，确保全链路一致的状态码语义。
- 关键成员与方法
  - 字段：code（状态码）、message（提示信息）、data（业务数据）。
  - 静态工厂：
    - success(T data)：返回成功响应，附带数据。
    - success()：返回成功响应，无数据。
    - error(int code, String message)：返回指定错误码与消息的错误响应。
    - error(String message)：返回默认错误码与消息的错误响应。
  - Getter：getCode()、getMessage()、getData()。
- 复杂度与性能
  - 对象创建开销极小；适合高频调用。
  - 建议将 Result 作为不可变对象使用（仅暴露 getter），避免后续修改导致不一致。
- 使用场景
  - Service 层返回业务结果，Controller 层直接透传或做轻量包装。
  - 与 PageResult<T> 组合，实现分页查询的统一返回。

```mermaid
classDiagram
class Result~T~ {
-int code
-String message
-T data
+success(data) : Result~T~
+success() : Result~T~
+error(code, message) : Result~T~
+error(message) : Result~T~
+getCode() : int
+getMessage() : String
+getData() : T
}
```

图表来源
- [Result.java:1-28](file://backend/framework/src/main/java/com/scaffold/framework/Result.java#L1-L28)

章节来源
- [Result.java:1-28](file://backend/framework/src/main/java/com/scaffold/framework/Result.java#L1-L28)

### ApiResponse<T> 与全局异常处理
- ApiResponse<T>
  - 面向HTTP接口的响应封装，结构与 Result<T> 类似，但更贴近对外契约。
  - 提供 success()/error() 静态工厂，便于在异常处理器中快速构造响应。
- GlobalExceptionHandler
  - 统一捕获 IllegalArgumentException、ApiRequestException、RuntimeException。
  - 根据异常类型设置合适的HTTP状态码，并返回 ApiResponse<Void>。
- ApiRequestException
  - 业务层抛出自定义异常，携带错误码与消息，便于上层统一处理。

```mermaid
flowchart TD
Start(["进入控制器"]) --> TryBlock["执行业务逻辑"]
TryBlock --> Success{"是否抛出异常?"}
Success -- "否" --> ReturnResult["返回Result/ApiResponse"]
Success -- "是" --> CatchIllegal["捕获IllegalArgumentException"]
CatchIllegal --> MapIllegal["映射为ApiResponse(400)"]
MapIllegal --> End(["结束"])
TryBlock --> CatchApi["捕获ApiRequestException"]
CatchApi --> MapApi["映射为ApiResponse(自定义code)"]
MapApi --> End
TryBlock --> CatchRuntime["捕获RuntimeException"]
CatchRuntime --> MapRuntime["映射为ApiResponse(500)"]
MapRuntime --> End
```

图表来源
- [GlobalExceptionHandler.java:1-31](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java#L1-L31)
- [ApiRequestException.java:1-23](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java#L1-L23)
- [ApiResponse.java:1-37](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java#L1-L37)

章节来源
- [ApiResponse.java:1-37](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java#L1-L37)
- [GlobalExceptionHandler.java:1-31](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java#L1-L31)
- [ApiRequestException.java:1-23](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java#L1-L23)

### PageResult<T> 分页封装
- 字段：list（数据列表）、total（总数）、pageNo（当前页）、pageSize（每页大小）。
- 常用方法：getList()、getTotal()、getPageNo()、getPageSize()、getTotalPages()。
- 典型用法：作为 Result<T>.data 的分页数据载体，配合前端分页组件展示。

```mermaid
classDiagram
class PageResult~T~ {
-T[] list
-long total
-int pageNo
-int pageSize
+getList() : T[]
+getTotal() : long
+getPageNo() : int
+getPageSize() : int
+getTotalPages() : int
}
```

图表来源
- [PageResult.java:1-29](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java#L1-L29)

章节来源
- [PageResult.java:1-29](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java#L1-L29)

## 依赖关系分析
- Result<T> 不依赖其他模块，属于纯数据封装，便于跨层复用。
- ApiResponse<T> 与 GlobalExceptionHandler 紧密耦合，形成“异常→统一响应”的闭环。
- ApiRequestException 由业务层抛出，被 GlobalExceptionHandler 捕获并映射为 ApiResponse。
- PageResult<T> 通常作为 Result<T>.data 的具体类型，体现领域数据与统一响应的解耦。

```mermaid
graph LR
R["Result<T>"] --> |被使用| C["Controller/Service"]
A["ApiResponse<T>"] --> |被返回| H["GlobalExceptionHandler"]
E["ApiRequestException"] --> |被捕获| H
P["PageResult<T>"] --> |作为data| R
```

图表来源
- [Result.java:1-28](file://backend/framework/src/main/java/com/scaffold/framework/Result.java#L1-L28)
- [ApiResponse.java:1-37](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java#L1-L37)
- [GlobalExceptionHandler.java:1-31](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java#L1-L31)
- [ApiRequestException.java:1-23](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java#L1-L23)
- [PageResult.java:1-29](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java#L1-L29)

章节来源
- [Result.java:1-28](file://backend/framework/src/main/java/com/scaffold/framework/Result.java#L1-L28)
- [ApiResponse.java:1-37](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java#L1-L37)
- [GlobalExceptionHandler.java:1-31](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java#L1-L31)
- [ApiRequestException.java:1-23](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java#L1-L23)
- [PageResult.java:1-29](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java#L1-L29)

## 性能考虑
- 对象创建成本极低，适合在热点路径频繁构造。
- 建议在 Service 层尽量返回不可变的 Result，避免后续修改引发并发问题。
- 对于大数据集，优先使用 PageResult<T> 分页返回，减少单次响应体积。
- 统一异常处理可减少分支判断，提升整体吞吐稳定性。

## 故障排查指南
- 常见错误码与含义
  - 200：成功（Result.success）
  - 500：服务器内部错误（Result.error(String)）
  - 400：请求参数错误（IllegalArgumentException 或 ApiRequestException 默认码）
- 定位步骤
  - 检查 Controller 是否正确返回 Result 或抛出 ApiRequestException。
  - 查看 GlobalExceptionHandler 是否按预期映射异常为 ApiResponse。
  - 确认前端对 code 的判断逻辑是否与后端一致。
- 调试建议
  - 在异常处理器中打印堆栈与请求上下文，便于复现问题。
  - 使用日志记录 Result.code 与 message，辅助快速定位。

章节来源
- [GlobalExceptionHandler.java:1-31](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java#L1-L31)
- [ApiRequestException.java:1-23](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java#L1-L23)
- [ApiResponse.java:1-37](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java#L1-L37)
- [Result.java:1-28](file://backend/framework/src/main/java/com/scaffold/framework/Result.java#L1-L28)

## 结论
Result<T> 提供了简洁、一致且可扩展的统一响应封装，结合 ApiResponse 与全局异常处理器，能够覆盖绝大多数 HTTP 接口的成功与失败场景。通过静态工厂方法与明确的错误码约定，开发者可以在 Controller/Service 层快速构建标准响应，降低样板代码与出错概率。配合 PageResult<T> 的分页能力，可进一步提升接口的一致性与可维护性。

## 附录
- 在 Controller 层的推荐用法（示例路径）
  - 成功返回（带数据）：调用 Result.success(data) 并在 Controller 中直接返回。
  - 成功返回（无数据）：调用 Result.success() 并在 Controller 中直接返回。
  - 错误返回（自定义码）：调用 Result.error(code, message) 或在 Service 中抛出 ApiRequestException(code, message)。
  - 错误返回（默认码）：调用 Result.error(message) 或在 Service 中抛出 ApiRequestException(message)。
- 最佳实践
  - 始终使用静态工厂方法构造响应，避免手动 new。
  - 将业务异常封装为 ApiRequestException，交由全局异常处理器统一处理。
  - 对分页接口使用 PageResult<T> 作为 data，避免一次性返回大量数据。
  - 在前端统一根据 code 判断成功/失败，并对 message 进行用户友好提示。

章节来源
- [Result.java:1-28](file://backend/framework/src/main/java/com/scaffold/framework/Result.java#L1-L28)
- [ApiResponse.java:1-37](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java#L1-L37)
- [GlobalExceptionHandler.java:1-31](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java#L1-L31)
- [ApiRequestException.java:1-23](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java#L1-L23)
- [PageResult.java:1-29](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java#L1-L29)