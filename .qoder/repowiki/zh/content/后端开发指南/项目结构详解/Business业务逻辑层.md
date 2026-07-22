# Business业务逻辑层

<cite>
**本文引用的文件**   
- [backend/business/src/main/java/com/scaffold/business/service/impl](file://backend/business/src/main/java/com/scaffold/business/service/impl)
- [backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)
- [backend/domain/src/main/java/com/scaffold/domain/entity](file://backend/domain/src/main/java/com/scaffold/domain/entity)
- [backend/domain/src/main/java/com/scaffold/domain/extra/mapper](file://backend/domain/src/main/java/com/scaffold/domain/extra/mapper)
- [backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java)
- [backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java)
- [backend/api/src/main/java/com/scaffold/api/controller](file://backend/api/src/main/java/com/scaffold/api/controller)
- [backend/framework/src/main/java/com/scaffold/framework/Result.java](file://backend/framework/src/main/java/com/scaffold/framework/Result.java)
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
本章节聚焦于Business业务逻辑层的设计与实现，围绕以下目标展开：
- 明确业务服务层的职责边界与分层定位
- 说明Service接口与实现类的组织方式
- 深入解释业务编排、事务管理、流程控制策略
- 介绍异常处理、日志记录、性能监控等横切关注点
- 阐述与Domain层的交互模式、DTO转换策略、外部系统集成方式
- 提供业务服务的开发规范与测试策略

## 项目结构
当前仓库采用多模块结构，后端包含API层、Business业务层、Domain领域层、Framework基础框架层。Business层位于backend/business模块，其源码目录为com.scaffold.business.service.impl，用于承载具体业务实现。

```mermaid
graph TB
subgraph "后端模块"
API["API层<br/>controller, common"]
BUSINESS["Business层<br/>service.impl"]
DOMAIN["Domain层<br/>entity, common, extra/mapper"]
FRAMEWORK["Framework层<br/>Result, Tuple2"]
end
API --> BUSINESS
BUSINESS --> DOMAIN
API --> FRAMEWORK
BUSINESS --> FRAMEWORK
```

图表来源
- [backend/api/src/main/java/com/scaffold/api/controller](file://backend/api/src/main/java/com/scaffold/api/controller)
- [backend/business/src/main/java/com/scaffold/business/service/impl](file://backend/business/src/main/java/com/scaffold/business/service/impl)
- [backend/domain/src/main/java/com/scaffold/domain/entity](file://backend/domain/src/main/java/com/scaffold/domain/entity)
- [backend/framework/src/main/java/com/scaffold/framework/Result.java](file://backend/framework/src/main/java/com/scaffold/framework/Result.java)

章节来源
- [backend/business/src/main/java/com/scaffold/business/service/impl](file://backend/business/src/main/java/com/scaffold/business/service/impl)
- [backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)
- [backend/domain/src/main/java/com/scaffold/domain/entity](file://backend/domain/src/main/java/com/scaffold/domain/entity)
- [backend/domain/src/main/java/com/scaffold/domain/extra/mapper](file://backend/domain/src/main/java/com/scaffold/domain/extra/mapper)
- [backend/api/src/main/java/com/scaffold/api/controller](file://backend/api/src/main/java/com/scaffold/api/controller)
- [backend/framework/src/main/java/com/scaffold/framework/Result.java](file://backend/framework/src/main/java/com/scaffold/framework/Result.java)

## 核心组件
Business业务逻辑层的核心职责包括：
- 编排跨实体的业务流程，协调多个Domain对象完成用例
- 封装事务边界，保证数据一致性
- 将外部系统调用、持久化访问进行抽象与隔离
- 统一异常与错误码，向上返回结构化响应
- 提供可测试的接口契约（Service接口）与实现（ServiceImpl）

在现有结构中，Business层以service.impl作为实现入口，面向Domain层的实体与分页通用模型进行交互；对外通过API层暴露能力，并借助Framework层的通用结果类型进行响应封装。

章节来源
- [backend/business/src/main/java/com/scaffold/business/service/impl](file://backend/business/src/main/java/com/scaffold/business/service/impl)
- [backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)
- [backend/framework/src/main/java/com/scaffold/framework/Result.java](file://backend/framework/src/main/java/com/scaffold/framework/Result.java)

## 架构总览
Business层处于API与Domain之间，承担“用例编排”的职责。典型请求流如下：
- API控制器接收请求，校验输入后委托给Business服务
- Business服务编排Domain实体操作、调用Mapper或外部系统
- 使用事务注解确保一致性，捕获并转换为业务异常
- 将结果包装为统一的Response/Result返回给API层

```mermaid
sequenceDiagram
participant Client as "客户端"
participant Controller as "API控制器"
participant Service as "Business服务"
participant Domain as "Domain实体/聚合"
participant Mapper as "数据访问(Mapper)"
participant Ext as "外部系统"
Client->>Controller : "HTTP请求"
Controller->>Service : "调用业务方法"
Service->>Domain : "读取/更新领域对象"
Service->>Mapper : "持久化查询/写入"
Mapper-->>Service : "数据结果"
Service->>Ext : "必要时调用外部服务"
Ext-->>Service : "外部响应"
Service-->>Controller : "业务结果"
Controller-->>Client : "统一响应"
```

图表来源
- [backend/api/src/main/java/com/scaffold/api/controller](file://backend/api/src/main/java/com/scaffold/api/controller)
- [backend/business/src/main/java/com/scaffold/business/service/impl](file://backend/business/src/main/java/com/scaffold/business/service/impl)
- [backend/domain/src/main/java/com/scaffold/domain/entity](file://backend/domain/src/main/java/com/scaffold/domain/entity)
- [backend/domain/src/main/java/com/scaffold/domain/extra/mapper](file://backend/domain/src/main/java/com/scaffold/domain/extra/mapper)

## 详细组件分析

### 业务服务层职责边界
- 面向用例的服务方法：每个服务方法对应一个明确的业务用例，避免“上帝类”
- 事务边界：在需要一致性的方法上声明事务，尽量缩小事务范围
- 编排与协调：组合多个Domain对象、Mapper与外部系统调用，形成完整流程
- 异常与错误码：抛出领域异常或应用异常，由全局异常处理器统一处理
- DTO转换：在边界处进行DTO与Domain对象的转换，保持领域纯净

章节来源
- [backend/business/src/main/java/com/scaffold/business/service/impl](file://backend/business/src/main/java/com/scaffold/business/service/impl)
- [backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java)

### Service接口与实现类组织
- 接口定义：按领域或用例划分包，如user、order等，每个用例一个接口方法
- 实现类命名：接口名+Impl，放在service.impl包下
- 依赖注入：通过构造器或字段注入依赖（Domain仓储、外部客户端、配置等）
- 单元测试：对接口编写Mock测试，验证编排逻辑与异常路径

章节来源
- [backend/business/src/main/java/com/scaffold/business/service/impl](file://backend/business/src/main/java/com/scaffold/business/service/impl)

### 业务编排与流程控制
- 顺序编排：按步骤执行子流程，任一失败快速失败并回滚
- 条件分支：根据前置状态或参数决定不同分支
- 重试与补偿：对易失败的外部调用增加重试与幂等设计，必要时引入补偿动作
- 异步与事件：对耗时操作可采用异步消息或事件驱动，降低主流程耦合

```mermaid
flowchart TD
Start(["进入服务方法"]) --> Validate["参数与权限校验"]
Validate --> Valid{"校验通过?"}
Valid -- "否" --> ThrowBizErr["抛出业务异常"]
Valid -- "是" --> LoadState["加载领域状态"]
LoadState --> Decision{"业务规则满足?"}
Decision -- "否" --> ThrowRuleErr["抛出规则异常"]
Decision -- "是" --> ExecuteStep1["执行业务步骤一"]
ExecuteStep1 --> Step2{"是否需要步骤二?"}
Step2 -- "是" --> ExecuteStep2["执行业务步骤二"]
Step2 -- "否" --> Persist["持久化变更"]
ExecuteStep2 --> Persist
Persist --> Commit["提交事务"]
Commit --> ReturnOk["返回成功结果"]
ThrowBizErr --> End(["结束"])
ThrowRuleErr --> End
ReturnOk --> End
```

图表来源
- [backend/business/src/main/java/com/scaffold/business/service/impl](file://backend/business/src/main/java/com/scaffold/business/service/impl)

### 事务管理与一致性
- 声明式事务：在服务方法上使用事务注解，确保原子性
- 事务传播：合理设置传播行为，避免不必要的大事务
- 只读优化：纯查询方法标记只读，提升性能
- 长事务规避：拆分大事务为小事务，减少锁持有时间

章节来源
- [backend/business/src/main/java/com/scaffold/business/service/impl](file://backend/business/src/main/java/com/scaffold/business/service/impl)

### 异常处理与错误码
- 业务异常：区分参数异常、规则异常、资源不存在等
- 全局处理：API层统一捕获并转换为标准响应体
- 错误码体系：为每种异常定义稳定错误码，便于前端与运维识别

```mermaid
classDiagram
class GlobalExceptionHandler {
+handleException(e) ApiResponse
}
class ApiResponse {
+code int
+message string
+data any
}
GlobalExceptionHandler --> ApiResponse : "生成统一响应"
```

图表来源
- [backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java)
- [backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java)

章节来源
- [backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java)
- [backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java)

### 日志记录与性能监控
- 日志级别：INFO记录关键流程，DEBUG记录调试信息，ERROR记录异常堆栈
- 上下文追踪：在请求链路中传递traceId，便于问题定位
- 指标埋点：对关键方法记录耗时、成功率、QPS等指标
- 慢查询告警：结合数据库与外部调用监控，发现瓶颈

章节来源
- [backend/business/src/main/java/com/scaffold/business/service/impl](file://backend/business/src/main/java/com/scaffold/business/service/impl)

### 与Domain层的交互模式
- 领域对象：通过Domain实体表达业务概念与不变式
- 分页模型：使用PageQuery与PageResult进行分页查询与返回
- 基类约定：BaseEntity提供通用字段（如ID、审计字段），减少重复代码
- 数据访问：通过Mapper或仓储接口访问数据，保持领域纯净

```mermaid
classDiagram
class BaseEntity {
+id
+createdAt
+updatedAt
}
class PageQuery {
+pageNum
+pageSize
}
class PageResult~T~ {
+list T[]
+total long
+pageNum int
+pageSize int
}
class DomainEntity {
<<领域实体>>
}
DomainEntity --|> BaseEntity
PageResult --> DomainEntity : "泛型承载"
```

图表来源
- [backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)
- [backend/domain/src/main/java/com/scaffold/domain/entity](file://backend/domain/src/main/java/com/scaffold/domain/entity)

章节来源
- [backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)
- [backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)
- [backend/domain/src/main/java/com/scaffold/domain/entity](file://backend/domain/src/main/java/com/scaffold/domain/entity)

### DTO转换策略
- 转换位置：在API层与Business层边界进行DTO与Domain对象转换
- 转换工具：使用MapStruct或手动转换器，避免在领域内出现传输对象
- 版本兼容：DTO演进时保持向后兼容，新增字段默认值处理
- 批量转换：对列表场景使用批量转换，减少循环开销

章节来源
- [backend/business/src/main/java/com/scaffold/business/service/impl](file://backend/business/src/main/java/com/scaffold/business/service/impl)
- [backend/api/src/main/java/com/scaffold/api/controller](file://backend/api/src/main/java/com/scaffold/api/controller)

### 外部系统集成方式
- 客户端抽象：将第三方SDK封装为内部客户端，隐藏差异
- 超时与重试：配置合理的超时、重试与退避策略
- 熔断降级：对不稳定依赖启用熔断与降级，保障主流程可用
- 幂等设计：对外部写操作提供幂等键，避免重复提交

章节来源
- [backend/business/src/main/java/com/scaffold/business/service/impl](file://backend/business/src/main/java/com/scaffold/business/service/impl)

## 依赖分析
Business层依赖Domain层的数据结构与访问接口，同时被API层调用。整体依赖方向清晰，无循环依赖风险。

```mermaid
graph LR
API["API层"] --> BUSINESS["Business层"]
BUSINESS --> DOMAIN["Domain层"]
API --> FRAMEWORK["Framework层"]
BUSINESS --> FRAMEWORK
```

图表来源
- [backend/api/src/main/java/com/scaffold/api/controller](file://backend/api/src/main/java/com/scaffold/api/controller)
- [backend/business/src/main/java/com/scaffold/business/service/impl](file://backend/business/src/main/java/com/scaffold/business/service/impl)
- [backend/domain/src/main/java/com/scaffold/domain/entity](file://backend/domain/src/main/java/com/scaffold/domain/entity)
- [backend/framework/src/main/java/com/scaffold/framework/Result.java](file://backend/framework/src/main/java/com/scaffold/framework/Result.java)

章节来源
- [backend/business/src/main/java/com/scaffold/business/service/impl](file://backend/business/src/main/java/com/scaffold/business/service/impl)
- [backend/domain/src/main/java/com/scaffold/domain/entity](file://backend/domain/src/main/java/com/scaffold/domain/entity)
- [backend/framework/src/main/java/com/scaffold/framework/Result.java](file://backend/framework/src/main/java/com/scaffold/framework/Result.java)

## 性能考虑
- 事务粒度：尽量缩小事务范围，避免长事务
- 只读优化：查询方法标记只读，利用连接池与缓存
- 分页与索引：合理使用分页与数据库索引，避免全表扫描
- 批量操作：合并多次I/O为批量操作，减少网络往返
- 外部调用：设置超时与并发限制，避免雪崩

[本节为通用指导，不直接分析具体文件]

## 故障排查指南
- 统一异常：确认全局异常处理器是否正确捕获并返回标准响应
- 错误码对照：依据错误码定位具体异常原因
- 日志追踪：结合traceId查看完整链路日志
- 慢查询定位：检查SQL与索引，评估是否需分批或改写
- 外部依赖：查看超时、重试与熔断日志，判断是否为外部抖动

章节来源
- [backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java)
- [backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java)

## 结论
Business业务逻辑层在本项目中承担用例编排与事务边界的职责，通过清晰的接口契约与实现组织，配合Domain层的领域模型与通用分页基类，形成了稳定的分层架构。建议在实际落地时完善Service接口与实现、统一异常与错误码、强化日志与监控，并在测试阶段覆盖关键用例与异常路径。

[本节为总结性内容，不直接分析具体文件]

## 附录

### 开发规范
- 命名规范：服务接口与方法语义清晰，实现类后缀Impl
- 包结构：按领域或用例划分包，避免跨层耦合
- 事务规范：只在必要方法加事务，优先使用只读事务
- 异常规范：区分参数、规则、系统异常，统一错误码
- 日志规范：关键路径打点，敏感信息脱敏

### 测试策略
- 单元测试：对服务方法进行Mock测试，覆盖正常与异常路径
- 集成测试：使用内存数据库或TestContainer，验证端到端流程
- 契约测试：确保API与服务之间的契约稳定
- 性能测试：对热点接口进行压测，评估吞吐与延迟

[本节为通用指导，不直接分析具体文件]