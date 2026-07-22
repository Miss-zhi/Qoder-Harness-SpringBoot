# Framework通用框架层

<cite>
**本文引用的文件**   
- [backend/framework/src/main/java/com/scaffold/framework/Result.java](file://backend/framework/src/main/java/com/scaffold/framework/Result.java)
- [backend/framework/src/main/java/com/scaffold/framework/truple/Tuple2.java](file://backend/framework/src/main/java/com/scaffold/framework/truple/Tuple2.java)
- [backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java)
- [backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java)
- [backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)
- [backend/pom.xml](file://backend/pom.xml)
- [backend/framework/pom.xml](file://backend/framework/pom.xml)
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
本章节聚焦于后端“Framework通用框架层”的设计与实现，说明其作为整个项目的技术基础所提供的核心组件与工具类。重点包括：
- Result统一响应封装的设计理念与使用方式
- Tuple2元组类的用途与典型场景
- 框架层的依赖管理、公共配置、异常处理基类等基础设施
- 自定义扩展点的开发指南与最佳实践

该框架层位于 backend/framework 模块，提供跨业务域通用的能力，被 api、domain 等上层模块复用，确保接口返回格式一致、常用数据结构抽象清晰、异常处理策略统一。

## 项目结构
后端采用分层与模块化组织，framework 为最底层的通用能力层，向上被 domain（领域模型与通用实体）、api（对外接口）等模块依赖。

```mermaid
graph TB
subgraph "后端模块"
framework["framework<br/>通用框架层"]
domain["domain<br/>领域与通用实体"]
api["api<br/>控制器与全局异常处理"]
end
api --> domain
api --> framework
domain --> framework
```

**图表来源**
- [backend/pom.xml](file://backend/pom.xml)
- [backend/framework/pom.xml](file://backend/framework/pom.xml)

**章节来源**
- [backend/pom.xml](file://backend/pom.xml)
- [backend/framework/pom.xml](file://backend/framework/pom.xml)

## 核心组件
本节概述 framework 模块提供的关键能力：
- 统一响应封装 Result：定义标准返回结构，便于前后端契约稳定与错误码治理
- 元组 Tuple2：轻量级双值容器，用于方法多返回值、键值对组合等场景
- 与 domain 的协作：PageQuery、PageResult、BaseEntity 等通用类型在框架之上构建领域通用能力
- 与 api 的协作：GlobalExceptionHandler 将业务异常转换为统一的 ApiResponse，结合 Result 形成一致的对外响应

**章节来源**
- [backend/framework/src/main/java/com/scaffold/framework/Result.java](file://backend/framework/src/main/java/com/scaffold/framework/Result.java)
- [backend/framework/src/main/java/com/scaffold/framework/truple/Tuple2.java](file://backend/framework/src/main/java/com/scaffold/framework/truple/Tuple2.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)
- [backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java)
- [backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java)

## 架构总览
下图展示了 framework 层在整体架构中的位置及与 domain、api 的交互关系。

```mermaid
graph TB
Client["客户端"] --> API["API 层<br/>GlobalExceptionHandler / ApiResponse"]
API --> Domain["Domain 层<br/>BaseEntity / PageQuery / PageResult"]
API --> Framework["Framework 层<br/>Result / Tuple2"]
Domain --> Framework
```

**图表来源**
- [backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java)
- [backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)
- [backend/framework/src/main/java/com/scaffold/framework/Result.java](file://backend/framework/src/main/java/com/scaffold/framework/Result.java)
- [backend/framework/src/main/java/com/scaffold/framework/truple/Tuple2.java](file://backend/framework/src/main/java/com/scaffold/framework/truple/Tuple2.java)

## 详细组件分析

### Result 统一响应封装
- 设计理念
  - 通过统一的结构体承载状态码、消息与数据载荷，保证接口返回一致性
  - 支持成功与失败两种路径的便捷构造，降低调用方判断成本
  - 与异常处理体系配合，使错误信息标准化输出
- 典型用法
  - 在 Service 或 Controller 中返回 Result 对象
  - 在 GlobalExceptionHandler 中将异常转换为 ApiResponse，再包装为 Result 进行输出
- 与其他组件的关系
  - 与 ApiResponse 协同：前者面向框架内部通用返回，后者面向对外 HTTP 响应
  - 与 Tuple2 协同：当需要同时返回两个相关值时，可将 Tuple2 作为 Result 的数据载荷

```mermaid
classDiagram
class Result {
+ "状态码"
+ "消息"
+ "数据载荷"
+ "成功构造器()"
+ "失败构造器()"
}
class ApiResponse {
+ "HTTP 响应结构"
+ "从异常转换"
}
class GlobalExceptionHandler {
+ "捕获异常"
+ "转换为 ApiResponse"
+ "包装为 Result"
}
GlobalExceptionHandler --> ApiResponse : "生成"
ApiResponse --> Result : "封装"
```

**图表来源**
- [backend/framework/src/main/java/com/scaffold/framework/Result.java](file://backend/framework/src/main/java/com/scaffold/framework/Result.java)
- [backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java)
- [backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java)

**章节来源**
- [backend/framework/src/main/java/com/scaffold/framework/Result.java](file://backend/framework/src/main/java/com/scaffold/framework/Result.java)
- [backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java)
- [backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java)

### Tuple2 元组类
- 设计目的
  - 提供轻量级的双值容器，避免为简单组合创建额外 DTO
  - 适用于键值对、统计结果、分页偏移量与总数等场景
- 使用建议
  - 仅在方法内临时组合两个强相关值时使用
  - 若长期存在或需序列化到外部系统，建议使用具名 DTO 提升可读性与稳定性
- 与 Result 的结合
  - 可将 Tuple2 作为 Result 的数据字段，例如返回“总数与是否还有下一页”的组合

```mermaid
classDiagram
class Tuple2~A,B~ {
+ "第一个元素"
+ "第二个元素"
+ "获取第一个()"
+ "获取第二个()"
}
class Result {
+ "数据载荷"
}
Result --> Tuple2 : "可作为数据载荷"
```

**图表来源**
- [backend/framework/src/main/java/com/scaffold/framework/truple/Tuple2.java](file://backend/framework/src/main/java/com/scaffold/framework/truple/Tuple2.java)
- [backend/framework/src/main/java/com/scaffold/framework/Result.java](file://backend/framework/src/main/java/com/scaffold/framework/Result.java)

**章节来源**
- [backend/framework/src/main/java/com/scaffold/framework/truple/Tuple2.java](file://backend/framework/src/main/java/com/scaffold/framework/truple/Tuple2.java)
- [backend/framework/src/main/java/com/scaffold/framework/Result.java](file://backend/framework/src/main/java/com/scaffold/framework/Result.java)

### 与 Domain 层的协作
- BaseEntity：为领域实体提供通用字段（如标识、审计信息等），减少重复代码
- PageQuery/PageResult：统一分页查询与分页返回结构，简化 DAO/Service 层分页逻辑
- 这些通用类型由 framework 提供基础能力，domain 在其上构建领域语义

```mermaid
classDiagram
class BaseEntity {
+ "通用标识"
+ "审计字段"
}
class PageQuery {
+ "页码"
+ "每页大小"
+ "排序条件"
}
class PageResult~T~ {
+ "数据列表"
+ "总数"
+ "页码"
+ "每页大小"
}
PageResult --> PageQuery : "基于查询参数"
```

**图表来源**
- [backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)

**章节来源**
- [backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)

### 异常处理流程（API 层）
- 流程要点
  - 控制器抛出 ApiRequestException 等业务异常
  - GlobalExceptionHandler 捕获并转换为 ApiResponse
  - 最终通过 Result 统一封装返回给客户端
- 好处
  - 错误码与消息集中管理
  - 前端无需关心具体异常类型，仅解析统一响应结构

```mermaid
sequenceDiagram
participant Client as "客户端"
participant Controller as "控制器"
participant Handler as "GlobalExceptionHandler"
participant Response as "ApiResponse/Result"
Client->>Controller : "发起请求"
Controller-->>Handler : "抛出 ApiRequestException"
Handler->>Response : "转换为 ApiResponse"
Response-->>Client : "返回统一响应"
```

**图表来源**
- [backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java)
- [backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java)
- [backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java)
- [backend/framework/src/main/java/com/scaffold/framework/Result.java](file://backend/framework/src/main/java/com/scaffold/framework/Result.java)

**章节来源**
- [backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java)
- [backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java)
- [backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java)
- [backend/framework/src/main/java/com/scaffold/framework/Result.java](file://backend/framework/src/main/java/com/scaffold/framework/Result.java)

### 复杂逻辑示例：分页查询处理流程
- 步骤概览
  - 接收 PageQuery 参数
  - 校验参数合法性
  - 执行数据库查询
  - 组装 PageResult
  - 通过 Result 返回
- 关键点
  - 参数校验失败直接返回失败响应
  - 查询异常由全局异常处理器统一处理

```mermaid
flowchart TD
Start(["入口"]) --> Validate["校验 PageQuery 参数"]
Validate --> Valid{"参数有效?"}
Valid -- "否" --> ReturnError["返回失败响应"]
Valid -- "是" --> QueryDB["执行分页查询"]
QueryDB --> DBOk{"查询成功?"}
DBOk -- "否" --> HandleErr["交由全局异常处理"]
DBOk -- "是" --> BuildResult["组装 PageResult"]
BuildResult --> Wrap["封装为 Result"]
Wrap --> End(["返回"])
HandleErr --> End
ReturnError --> End
```

[本图为概念性流程图，不直接映射具体源码文件]

## 依赖分析
- 模块依赖关系
  - api 依赖 framework 与 domain
  - domain 依赖 framework
- 依赖原则
  - 低耦合：framework 不反向依赖上层模块
  - 高内聚：framework 仅提供通用能力，不包含业务逻辑

```mermaid
graph LR
framework["framework"]
domain["domain"]
api["api"]
domain --> framework
api --> framework
api --> domain
```

**图表来源**
- [backend/pom.xml](file://backend/pom.xml)
- [backend/framework/pom.xml](file://backend/framework/pom.xml)

**章节来源**
- [backend/pom.xml](file://backend/pom.xml)
- [backend/framework/pom.xml](file://backend/framework/pom.xml)

## 性能考虑
- Result 与 ApiResponse 的序列化开销
  - 建议在非必要情况下避免嵌套过深的对象结构
  - 对大数据集优先使用分页（PageQuery/PageResult）
- Tuple2 的使用边界
  - 仅用于轻量组合，避免在高频路径中频繁分配新对象
- 异常处理的性能
  - 尽量在业务层提前校验参数，减少异常抛出的频率
  - 将可预期的错误以正常返回路径处理，而非异常路径

[本节为通用指导，不直接分析具体文件]

## 故障排查指南
- 常见问题
  - 返回结构不一致：检查是否在多处混用不同的响应对象
  - 错误码缺失或含义不清：确认 ApiRequestException 的错误码定义与 GlobalExceptionHandler 的映射
  - 分页参数非法导致查询失败：在入口处增加参数校验并返回明确错误信息
- 定位思路
  - 查看 GlobalExceptionHandler 的异常转换逻辑
  - 核对 Result 的状态码与消息字段是否符合约定
  - 检查 PageQuery/PageResult 的字段是否完整传递

**章节来源**
- [backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java)
- [backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java)
- [backend/framework/src/main/java/com/scaffold/framework/Result.java](file://backend/framework/src/main/java/com/scaffold/framework/Result.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)

## 结论
Framework 通用框架层通过 Result 统一响应、Tuple2 元组、以及 domain 层的通用实体与分页模型，为上层模块提供了稳定、一致且易用的基础设施。配合 api 层的全局异常处理，实现了错误信息的标准化与前后端契约的统一。遵循本文的最佳实践与扩展指南，可在保持架构清晰的同时快速迭代业务功能。

## 附录

### 自定义扩展点开发指南
- 扩展统一响应
  - 在 Result 基础上增加特定业务字段时，建议新增子类或包装器，避免破坏既有契约
  - 在 GlobalExceptionHandler 中新增异常类型到 ApiResponse 的映射
- 扩展元组
  - 如需三元组或多值组合，可参考 Tuple2 的实现模式新增 Tuple3 等，但应谨慎评估必要性
- 扩展分页能力
  - 在 PageQuery/PageResult 基础上增加排序、过滤等高级特性，保持向后兼容
- 最佳实践
  - 变更需具备明确的业务价值与兼容性评估
  - 新增能力应在 framework 层完成，供 domain 与 api 共同复用
  - 文档与测试同步更新，确保团队理解一致

[本节为通用指导，不直接分析具体文件]