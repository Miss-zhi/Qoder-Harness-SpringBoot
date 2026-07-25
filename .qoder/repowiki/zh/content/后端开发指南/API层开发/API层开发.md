# API层开发

<cite>
**本文引用的文件**   
- [ApiResponse.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java)
- [ApiRequestException.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java)
- [GlobalExceptionHandler.java](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java)
- [ScaffoldApplication.java](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java)
- [application.yml](file://backend/api/src/main/resources/application.yml)
- [pom.xml（聚合根）](file://backend/pom.xml)
- [api模块pom.xml](file://backend/api/pom.xml)
- [Result.java](file://backend/framework/src/main/java/com/scaffold/framework/Result.java)
- [BaseEntity.java](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java)
- [PageQuery.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)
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
10. [附录：API开发示例与规范](#附录api开发示例与规范)

## 简介
本指南面向API层开发者，聚焦Controller层的开发规范与最佳实践。内容涵盖RESTful API设计原则、请求参数校验、响应数据格式化、统一响应格式ApiResponse的使用、全局异常处理GlobalExceptionHandler的实现原理与自定义异常ApiRequestException的分类处理，以及横切关注点（权限控制、日志记录）的处理方式。文档同时提供GET、POST、PUT、DELETE等HTTP方法的完整实现建议与示例路径，帮助团队建立一致、可维护的API开发标准。

## 项目结构
后端采用多模块Maven工程，API层位于api模块，业务逻辑在business模块，领域模型在domain模块，通用结果封装在framework模块。应用入口为ScaffoldApplication，统一配置在application.yml中。

```mermaid
graph TB
subgraph "API模块"
A["ScaffoldApplication"]
B["GlobalExceptionHandler"]
C["ApiResponse"]
D["ApiRequestException"]
end
subgraph "Framework模块"
E["Result"]
end
subgraph "Domain模块"
F["BaseEntity"]
G["PageQuery"]
H["PageResult"]
end
A --> B
A --> C
A --> D
A --> E
A --> F
A --> G
A --> H
```

图表来源
- [ScaffoldApplication.java:11-14](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java#L11-L14)
- [GlobalExceptionHandler.java:11-31](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java#L11-L31)
- [ApiResponse.java:6-37](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java#L6-L37)
- [ApiRequestException.java:6-23](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java#L6-L23)
- [Result.java:6-28](file://backend/framework/src/main/java/com/scaffold/framework/Result.java#L6-L28)
- [BaseEntity.java:6-18](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java#L6-L18)
- [PageQuery.java:6-24](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java#L6-L24)
- [PageResult.java:8-29](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java#L8-L29)

章节来源
- [ScaffoldApplication.java:11-14](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java#L11-L14)
- [application.yml:3-15](file://backend/api/src/main/resources/application.yml#L3-L15)
- [pom.xml（聚合根）:21-29](file://backend/pom.xml#L21-L29)
- [api模块pom.xml:13-17](file://backend/api/pom.xml#L13-L17)

## 核心组件
- ApiResponse<T>：统一的API响应体，包含code、message、data字段，提供success/error静态工厂方法，便于Controller直接返回标准化响应。
- ApiRequestException：自定义运行时异常，携带错误码与消息，用于业务侧快速抛出并交由全局异常处理器统一捕获。
- GlobalExceptionHandler：基于@RestControllerAdvice的全局异常处理器，集中处理非法参数、自定义异常及未捕获运行时异常，统一返回ApiResponse。
- Result<T>：框架层通用结果封装，与ApiResponse语义相近但独立存在；建议在API层优先使用ApiResponse以保持一致性。
- PageQuery/PageResult：分页查询与分页结果的通用数据结构，便于Controller与Service之间传递分页信息。
- BaseEntity：领域实体基类，包含id、createdAt、updatedAt等通用字段，便于统一审计与序列化。

章节来源
- [ApiResponse.java:6-37](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java#L6-L37)
- [ApiRequestException.java:6-23](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java#L6-L23)
- [GlobalExceptionHandler.java:11-31](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java#L11-L31)
- [Result.java:6-28](file://backend/framework/src/main/java/com/scaffold/framework/Result.java#L6-L28)
- [PageQuery.java:6-24](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java#L6-L24)
- [PageResult.java:8-29](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java#L8-L29)
- [BaseEntity.java:6-18](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java#L6-L18)

## 架构总览
API层通过Spring MVC接收HTTP请求，Controller调用业务服务后返回ApiResponse。全局异常处理器拦截各类异常并转换为统一响应。MyBatis与数据库通过application.yml进行配置，启动类扫描必要的包路径。

```mermaid
sequenceDiagram
participant Client as "客户端"
participant Controller as "Controller"
participant Service as "Service"
participant DB as "数据库"
participant ExHandler as "GlobalExceptionHandler"
Client->>Controller : "HTTP请求(GET/POST/PUT/DELETE)"
Controller->>Controller : "参数校验/鉴权/日志"
Controller->>Service : "调用业务方法"
Service-->>Controller : "业务结果或抛出异常"
Controller-->>Client : "ApiResponse(成功/失败)"
Note over Controller,Service : "正常流程"
Controller->>ExHandler : "抛出异常时由AOP拦截"
ExHandler-->>Client : "统一错误ApiResponse"
```

图表来源
- [GlobalExceptionHandler.java:11-31](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java#L11-L31)
- [application.yml:3-15](file://backend/api/src/main/resources/application.yml#L3-L15)

## 详细组件分析

### ApiResponse统一响应格式
- 字段说明
  - code：业务状态码（如200表示成功，其他值表示失败）
  - message：人类可读的消息描述
  - data：业务数据载体，泛型支持任意类型
- 使用建议
  - 成功场景：使用success(data)或success()
  - 失败场景：使用error(code, message)
  - 避免在Controller中手动拼装JSON，统一通过ApiResponse保证一致性

章节来源
- [ApiResponse.java:6-37](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java#L6-L37)

### ApiRequestException自定义异常
- 用途
  - 在Controller或Service中快速抛出业务异常，携带错误码与消息
- 分类建议
  - 参数校验失败：抛出带400码的异常
  - 权限不足：抛出带401/403码的异常
  - 资源不存在：抛出带404码的异常
  - 业务规则冲突：抛出带409码的异常
- 注意
  - 不要将系统级异常混入业务异常，保持异常边界清晰

章节来源
- [ApiRequestException.java:6-23](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java#L6-L23)

### GlobalExceptionHandler全局异常处理
- 功能
  - 捕获IllegalArgumentException并返回400错误
  - 捕获ApiRequestException并返回对应错误码
  - 捕获RuntimeException并返回500错误
- 扩展建议
  - 新增特定异常处理器（如@ExceptionHandler(BusinessException.class)）
  - 结合日志记录器输出堆栈与上下文信息
  - 区分HTTP状态码与业务码，确保前端能正确识别

章节来源
- [GlobalExceptionHandler.java:11-31](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java#L11-L31)

### 分页与基础实体
- PageQuery
  - pageNo、pageSize默认值与偏移量计算
- PageResult
  - list、total、pageNo、pageSize、totalPages等字段
- BaseEntity
  - id、createdAt、updatedAt等通用审计字段

章节来源
- [PageQuery.java:6-24](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java#L6-L24)
- [PageResult.java:8-29](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java#L8-L29)
- [BaseEntity.java:6-18](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java#L6-L18)

### 应用启动与配置
- ScaffoldApplication
  - @SpringBootApplication启用自动装配
  - @ComponentScan扫描api/business/domain包
  - @MapperScan扫描mapper接口
- application.yml
  - server.port、datasource、mybatis配置项

章节来源
- [ScaffoldApplication.java:11-14](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java#L11-L14)
- [application.yml:3-15](file://backend/api/src/main/resources/application.yml#L3-L15)

## 依赖关系分析
- api模块依赖framework与business模块，引入spring-boot-starter-web
- 聚合根管理各模块版本与插件（Checkstyle、JaCoCo、Failsafe）
- domain模块提供基础实体与分页模型，被api与business复用

```mermaid
graph LR
API["scaffold-api"] --> FW["scaffold-framework"]
API --> BUS["scaffold-business"]
API --> WEB["spring-boot-starter-web"]
ROOT["聚合根pom.xml"] --> API
ROOT --> FW
ROOT --> BUS
ROOT --> DOM["scaffold-domain"]
```

图表来源
- [api模块pom.xml:13-17](file://backend/api/pom.xml#L13-L17)
- [pom.xml（聚合根）:21-29](file://backend/pom.xml#L21-L29)

章节来源
- [api模块pom.xml:13-17](file://backend/api/pom.xml#L13-L17)
- [pom.xml（聚合根）:21-29](file://backend/pom.xml#L21-L29)

## 性能考虑
- 统一响应体减少重复代码，提升序列化效率
- 分页查询避免全表扫描，合理使用offset与limit
- 异常处理集中化，减少分支判断带来的CPU开销
- MyBatis开启驼峰映射，简化SQL与实体映射成本

[本节为通用指导，不直接分析具体文件]

## 故障排查指南
- 常见异常分类
  - IllegalArgumentException：参数校验失败，检查Controller参数绑定与校验注解
  - ApiRequestException：业务异常，检查错误码与消息是否合理
  - RuntimeException：未捕获异常，查看日志定位堆栈
- 排查步骤
  - 确认GlobalExceptionHandler是否正确注册
  - 检查application.yml中的端口与数据库配置
  - 验证ApiResponse与前端解析的一致性

章节来源
- [GlobalExceptionHandler.java:11-31](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java#L11-L31)
- [application.yml:3-15](file://backend/api/src/main/resources/application.yml#L3-L15)

## 结论
通过统一响应格式、自定义异常与全局异常处理，API层实现了高内聚、低耦合的错误处理机制。配合分页与基础实体，提升了开发与维护效率。建议团队遵循本文档的规范，持续完善异常分类与横切关注点处理，保障API的一致性与可观测性。

[本节为总结性内容，不直接分析具体文件]

## 附录：API开发示例与规范

### RESTful API设计原则
- 资源命名使用名词复数，避免动词
- HTTP方法语义明确：GET读取、POST创建、PUT更新、DELETE删除
- URL层级清晰，避免过深嵌套
- 状态码与业务码分离，HTTP状态码反映传输层状态，业务码反映领域状态

### 请求参数验证
- 使用JSR-303/380注解（如@NotNull、@Size、@Email）进行参数校验
- 校验失败时抛出ApiRequestException或触发全局异常处理器返回400
- 复杂对象建议使用DTO封装，避免直接暴露领域模型

### 响应数据格式化
- 统一使用ApiResponse包裹数据，确保code/message/data三要素
- 列表数据使用PageResult封装，包含list、total、pageNo、pageSize
- 避免在响应中包含敏感信息或调试信息

### 权限控制与日志记录
- 权限控制可通过AOP或拦截器实现，统一在Controller前进行鉴权
- 日志记录建议分层：访问日志、业务日志、异常日志
- 敏感操作需记录操作人、时间、IP、参数摘要

### 完整HTTP方法示例（路径参考）
- GET /api/resource/{id}：根据ID获取资源
- POST /api/resource：创建新资源
- PUT /api/resource/{id}：更新资源
- DELETE /api/resource/{id}：删除资源

章节来源
- [ApiResponse.java:6-37](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java#L6-L37)
- [ApiRequestException.java:6-23](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java#L6-L23)
- [GlobalExceptionHandler.java:11-31](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java#L11-L31)
- [PageQuery.java:6-24](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java#L6-24)
- [PageResult.java:8-29](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java#L8-29)