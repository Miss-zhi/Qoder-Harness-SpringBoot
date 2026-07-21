# API参考

<cite>
**本文引用的文件**
- [HarnessApplication.java](file://backend/api/src/main/java/com/harness/api/HarnessApplication.java)
- [application.yml](file://backend/api/src/main/resources/application.yml)
- [UserController.java](file://backend/api/src/main/java/com/harness/api/controller/UserController.java)
- [MemoryController.java](file://backend/api/src/main/java/com/harness/api/controller/MemoryController.java)
- [RoleController.java](file://backend/api/src/main/java/com/harness/api/controller/RoleController.java)
- [MemorySessionController.java](file://backend/api/src/main/java/com/harness/api/controller/MemorySessionController.java)
- [RoleService.java](file://backend/business/src/main/java/com/harness/business/service/RoleService.java)
- [MemorySessionService.java](file://backend/business/src/main/java/com/harness/business/service/MemorySessionService.java)
- [RoleMapper.java](file://backend/domain/src/main/java/com/harness/domain/mapper/RoleMapper.java)
- [MemorySessionProvider.java](file://backend/component-memory/src/main/java/com/harness/component/memory/interfaces/MemorySessionProvider.java)
- [UserBizService.java](file://backend/business/src/main/java/com/harness/business/service/UserBizService.java)
- [MemoryBizService.java](file://backend/business/src/main/java/com/harness/business/service/MemoryBizService.java)
- [UserBizServiceImpl.java](file://backend/business/src/main/java/com/harness/business/service/UserBizServiceImpl.java)
- [MemoryBizServiceImpl.java](file://backend/business/src/main/java/com/harness/business/service/MemoryBizServiceImpl.java)
- [UserService.java](file://backend/component-user/src/main/java/com/harness/component/user/interfaces/UserService.java)
- [MemoryService.java](file://backend/component-memory/src/main/java/com/harness/component/memory/interfaces/MemoryService.java)
- [UserServiceImpl.java](file://backend/component-user/src/main/java/com/harness/component/user/implementations/UserServiceImpl.java)
- [MemoryServiceImpl.java](file://backend/component-memory/src/main/java/com/harness/component/memory/implementations/MemoryServiceImpl.java)
- [UserProvider.java](file://backend/component-user/src/main/java/com/harness/component/user/interfaces/UserProvider.java)
- [MemoryProvider.java](file://backend/component-memory/src/main/java/com/harness/component/memory/interfaces/MemoryProvider.java)
- [UserDTO.java](file://backend/component-user/src/main/java/com/harness/component/user/interfaces/dto/UserDTO.java)
- [MemoryItemDTO.java](file://backend/component-memory/src/main/java/com/harness/component/memory/interfaces/dto/MemoryItemDTO.java)
- [MemorySessionDTO.java](file://backend/component-memory/src/main/java/com/harness/component/memory/interfaces/dto/MemorySessionDTO.java)
- [MemoryMessageDTO.java](file://backend/component-memory/src/main/java/com/harness/component/memory/interfaces/dto/MemoryMessageDTO.java)
- [Role.java](file://backend/domain/src/main/java/com/harness/domain/entity/Role.java)
- [User.java](file://backend/domain/src/main/java/com/harness/domain/entity/User.java)
- [MemoryItem.java](file://backend/domain/src/main/java/com/harness/domain/entity/MemoryItem.java)
- [MemorySession.java](file://backend/domain/src/main/java/com/harness/domain/entity/MemorySession.java)
- [MemoryMessage.java](file://backend/domain/src/main/java/com/harness/domain/entity/MemoryMessage.java)
- [http.ts](file://web/src/infra/http.ts)
- [userService.ts](file://web/src/service/userService.ts)
- [memoryService.ts](file://web/src/service/memoryService.ts)
- [memorySessionService.ts](file://web/src/service/memorySessionService.ts)
- [step1_create_role.sql](file://sql/2026-06-29/step1_create_role.sql)
- [step3_create_memory_session.sql](file://sql/2026-06-29/step3_create_memory_session.sql)
</cite>

## 目录
1. [简介](#简介)
2. [项目结构](#项目结构)
3. [核心组件](#核心组件)
4. [架构总览](#架构总览)
5. [详细组件分析](#详细组件分析)
6. [依赖分析](#依赖分析)
7. [性能与可扩展性](#性能与可扩展性)
8. [故障排查指南](#故障排查指南)
9. [结论](#结论)
10. [附录：API规范与示例](#附录api规范与示例)

## 简介
本文件为 Harness 后端系统的完整 API 参考文档，覆盖用户管理、角色管理与记忆管理三大模块的 RESTful 接口。内容包括：
- 所有端点的 HTTP 方法、URL 模式、请求参数与响应格式
- 典型请求/响应示例（以路径代替具体值）
- 认证机制、错误处理与状态码说明
- 版本控制策略与向后兼容性建议
- 速率限制、安全与最佳实践
- 测试工具与调试技巧

## 项目结构
后端采用多层架构：
- API 层：Spring Boot 控制器，暴露 REST 接口
- 业务层：面向用例的服务接口与实现
- 组件层：领域服务与数据访问抽象（Provider）
- 领域层：实体类
- 前端层：基于 Axios 的 HTTP 客户端与服务封装

```mermaid
graph TB
subgraph "API 层"
UC["UserController"]
RC["RoleController"]
MC["MemoryController"]
MSC["MemorySessionController"]
end
subgraph "业务层"
UBSI["UserBizServiceImpl"]
RBSI["RoleService"]
MBSI["MemoryBizServiceImpl"]
MSBSI["MemorySessionService"]
end
subgraph "组件层"
US["UserService"]
RS["RoleService"]
MPS["MemoryService"]
MSS["MemorySessionService"]
end
subgraph "领域层"
UE["User"]
RE["Role"]
ME["MemoryItem"]
MSE["MemorySession"]
MME["MemoryMessage"]
end
UC --> UBSI
RC --> RBSI
MC --> MBSI
MSC --> MSBSI
UBSI --> US
RBSI --> RS
MBSI --> MPS
MSBSI --> MSS
US --> UE
RS --> RE
MPS --> ME
MSS --> MSE
MSS --> MME
```

**图表来源**
- [RoleController.java:12-46](file://backend/api/src/main/java/com/harness/api/controller/RoleController.java#L12-L46)
- [MemorySessionController.java:13-67](file://backend/api/src/main/java/com/harness/api/controller/MemorySessionController.java#L13-L67)
- [RoleService.java:11-42](file://backend/business/src/main/java/com/harness/business/service/RoleService.java#L11-L42)
- [MemorySessionService.java:18-134](file://backend/business/src/main/java/com/harness/business/service/MemorySessionService.java#L18-L134)

**章节来源**
- [HarnessApplication.java:1-15](file://backend/api/src/main/java/com/harness/api/HarnessApplication.java#L1-L15)
- [application.yml:1-14](file://backend/api/src/main/resources/application.yml#L1-L14)

## 核心组件
- 应用入口与扫描范围：应用启动类负责组件扫描，确保 API、业务、领域与组件包被纳入容器管理。
- 数据源与 MyBatis 配置：通过 application.yml 指定 MySQL 连接信息与 MyBatis 下划线转驼峰映射。

**章节来源**
- [HarnessApplication.java:7-8](file://backend/api/src/main/java/com/harness/api/HarnessApplication.java#L7-L8)
- [application.yml:1-14](file://backend/api/src/main/resources/application.yml#L1-L14)

## 架构总览
下图展示了从控制器到服务、再到 Provider 与实体的数据流与职责分层。

```mermaid
sequenceDiagram
participant C as "客户端"
participant API as "控制器"
participant SVC as "业务服务实现"
participant S as "组件服务"
participant P as "Provider"
participant E as "实体"
C->>API : "HTTP 请求"
API->>SVC : "委派业务逻辑"
SVC->>S : "调用组件服务"
S->>P : "执行数据操作"
P-->>S : "返回领域对象/DTO"
S-->>SVC : "返回 DTO"
SVC-->>API : "返回 DTO"
API-->>C : "HTTP 响应"
```

**图表来源**
- [RoleController.java:22-45](file://backend/api/src/main/java/com/harness/api/controller/RoleController.java#L22-L45)
- [MemorySessionController.java:23-66](file://backend/api/src/main/java/com/harness/api/controller/MemorySessionController.java#L23-L66)
- [RoleService.java:20-41](file://backend/business/src/main/java/com/harness/business/service/RoleService.java#L20-L41)
- [MemorySessionService.java:29-110](file://backend/business/src/main/java/com/harness/business/service/MemorySessionService.java#L29-L110)

## 详细组件分析

### 用户管理 API
- 基础路径：/api/users
- 支持操作：
  - 列表查询、按 ID 查询、创建、更新、删除

端点定义与行为
- GET /api/users
  - 功能：获取用户列表
  - 响应：数组，元素为用户对象
- GET /api/users/{id}
  - 路径参数：id（Long）
  - 响应：单个用户对象
- POST /api/users
  - 请求体：用户对象（不含自增 id）
  - 响应：创建后的用户对象
- PUT /api/users/{id}
  - 路径参数：id（Long）
  - 请求体：用户对象（部分字段可选）
  - 响应：更新后的用户对象
- DELETE /api/users/{id}
  - 路径参数：id（Long）
  - 响应：无内容（204）

数据模型（UserDTO）
- 字段：id、username、email、avatar、createdAt、updatedAt
- 类型：Long、String、String、String、Long、Long

**章节来源**
- [UserController.java:19-42](file://backend/api/src/main/java/com/harness/api/controller/UserController.java#L19-L42)
- [UserBizService.java:6-12](file://backend/business/src/main/java/com/harness/business/service/UserBizService.java#L6-L12)
- [UserBizServiceImpl.java:18-41](file://backend/business/src/main/java/com/harness/business/service/UserBizServiceImpl.java#L18-L41)
- [UserServiceImpl.java:19-42](file://backend/component-user/src/main/java/com/harness/component/user/implementations/UserServiceImpl.java#L19-L42)
- [UserDTO.java:3-28](file://backend/component-user/src/main/java/com/harness/component/user/interfaces/dto/UserDTO.java#L3-L28)
- [User.java:3-28](file://backend/domain/src/main/java/com/harness/domain/entity/User.java#L3-L28)

### 角色管理 API
- 基础路径：/api/roles
- 支持操作：
  - 列表查询、按 ID 查询、创建、更新、删除

端点定义与行为
- GET /api/roles
  - 功能：获取角色列表
  - 响应：数组，元素为角色对象
- GET /api/roles/{id}
  - 路径参数：id（Long）
  - 响应：单个角色对象
- POST /api/roles
  - 请求体：角色对象（不含自增 id）
  - 响应：创建后的角色对象
- PUT /api/roles/{id}
  - 路径参数：id（Long）
  - 请求体：角色对象（部分字段可选）
  - 响应：更新后的角色对象
- DELETE /api/roles/{id}
  - 路径参数：id（Long）
  - 响应：无内容（204）

数据模型（Role）
- 字段：id、name、description、createdAt、updatedAt
- 类型：Long、String、String、Long、Long

**章节来源**
- [RoleController.java:22-45](file://backend/api/src/main/java/com/harness/api/controller/RoleController.java#L22-L45)
- [RoleService.java:20-41](file://backend/business/src/main/java/com/harness/business/service/RoleService.java#L20-L41)
- [RoleMapper.java:14-28](file://backend/domain/src/main/java/com/harness/domain/mapper/RoleMapper.java#L14-L28)
- [Role.java:6-27](file://backend/domain/src/main/java/com/harness/domain/entity/Role.java#L6-L27)

### 记忆管理 API
- 基础路径：/api/memory-items
- 支持操作：
  - 列表查询、按 ID 查询、创建、更新、删除

端点定义与行为
- GET /api/memory-items
  - 功能：获取记忆项列表
  - 响应：数组，元素为记忆项对象
- GET /api/memory-items/{id}
  - 路径参数：id（Long）
  - 响应：单个记忆项对象
- POST /api/memory-items
  - 请求体：记忆项对象（不含自增 id）
  - 响应：创建后的记忆项对象
- PUT /api/memory-items/{id}
  - 路径参数：id（Long）
  - 请求体：记忆项对象（部分字段可选）
  - 响应：更新后的记忆项对象
- DELETE /api/memory-items/{id}
  - 路径参数：id（Long）
  - 响应：无内容（204）

数据模型（MemoryItemDTO）
- 字段：id、title、content、tags、createdAt、updatedAt
- 类型：Long、String、String、String、Long、Long

**章节来源**
- [MemoryController.java:19-42](file://backend/api/src/main/java/com/harness/api/controller/MemoryController.java#L19-L42)
- [MemoryBizService.java:6-12](file://backend/business/src/main/java/com/harness/business/service/MemoryBizService.java#L6-L12)
- [MemoryBizServiceImpl.java:18-41](file://backend/business/src/main/java/com/harness/business/service/MemoryBizServiceImpl.java#L18-L41)
- [MemoryServiceImpl.java:19-42](file://backend/component-memory/src/main/java/com/harness/component/memory/implementations/MemoryServiceImpl.java#L19-L42)
- [MemoryItemDTO.java:3-28](file://backend/component-memory/src/main/java/com/harness/component/memory/interfaces/dto/MemoryItemDTO.java#L3-L28)
- [MemoryItem.java:3-28](file://backend/domain/src/main/java/com/harness/domain/entity/MemoryItem.java#L3-L28)

### 记忆会话管理 API
- 基础路径：/api/memory-sessions
- 支持操作：
  - 列表查询、按 ID 查询、创建、关闭会话、删除
  - 获取消息列表、添加消息、删除消息、清空消息

端点定义与行为
- GET /api/memory-sessions
  - 功能：获取记忆会话列表
  - 响应：数组，元素为记忆会话对象
- GET /api/memory-sessions/{id}
  - 路径参数：id（Long）
  - 响应：单个记忆会话对象
- POST /api/memory-sessions
  - 请求体：记忆会话对象（不含自增 id）
  - 响应：创建后的记忆会话对象
- PUT /api/memory-sessions/{id}/close
  - 路径参数：id（Long）
  - 功能：关闭指定会话
  - 响应：关闭后的记忆会话对象
- DELETE /api/memory-sessions/{id}
  - 路径参数：id（Long）
  - 响应：无内容（204）

消息管理端点
- GET /api/memory-sessions/{id}/messages
  - 路径参数：id（Long）
  - 功能：获取会话消息列表
  - 响应：数组，元素为消息对象
- POST /api/memory-sessions/{id}/messages
  - 路径参数：id（Long）
  - 请求体：消息对象
  - 响应：添加后的消息对象
- DELETE /api/memory-sessions/{id}/messages/{msgId}
  - 路径参数：id（Long）、msgId（Long）
  - 功能：删除指定消息
  - 响应：无内容（204）
- DELETE /api/memory-sessions/{id}/messages
  - 路径参数：id（Long）
  - 功能：清空会话所有消息
  - 响应：无内容（204）

数据模型
- 记忆会话（MemorySessionDTO）
  - 字段：id、userId、title、status、createdAt、updatedAt
  - 类型：Long、Long、String、String、Long、Long
- 记忆消息（MemoryMessageDTO）
  - 字段：id、sessionId、role、content、metadata、sequenceNo、createdAt
  - 类型：Long、Long、String、String、String、Integer、Long

**章节来源**
- [MemorySessionController.java:23-66](file://backend/api/src/main/java/com/harness/api/controller/MemorySessionController.java#L23-L66)
- [MemorySessionService.java:29-110](file://backend/business/src/main/java/com/harness/business/service/MemorySessionService.java#L29-L110)
- [MemorySessionProvider.java:15-35](file://backend/component-memory/src/main/java/com/harness/component/memory/interfaces/MemorySessionProvider.java#L15-L35)
- [MemorySessionDTO.java:7-32](file://backend/component-memory/src/main/java/com/harness/component/memory/interfaces/dto/MemorySessionDTO.java#L7-L32)
- [MemoryMessageDTO.java:7-36](file://backend/component-memory/src/main/java/com/harness/component/memory/interfaces/dto/MemoryMessageDTO.java#L7-L36)
- [MemorySession.java:1-50](file://backend/domain/src/main/java/com/harness/domain/entity/MemorySession.java#L1-L50)
- [MemoryMessage.java:1-50](file://backend/domain/src/main/java/com/harness/domain/entity/MemoryMessage.java#L1-L50)

### 前端调用示例（参考）
- 基础客户端：/api 前缀，统一拦截器输出错误日志
- 用户服务封装：提供 list/getById/create/update/delete
- 角色服务封装：提供 list/getById/create/update/delete
- 记忆服务封装：提供 list/getById/create/update/delete
- 记忆会话服务封装：提供 list/getById/create/close/delete 及消息管理

**章节来源**
- [http.ts:3-11](file://web/src/infra/http.ts#L3-L11)
- [userService.ts:12-18](file://web/src/service/userService.ts#L12-L18)
- [memoryService.ts:12-18](file://web/src/service/memoryService.ts#L12-L18)
- [memorySessionService.ts:24-51](file://web/src/service/memorySessionService.ts#L24-L51)

## 依赖分析
- 控制器依赖业务服务接口；业务实现依赖组件服务接口；组件服务依赖 Provider 接口；Provider 最终操作领域实体或映射对象。
- 该分层解耦清晰，便于替换底层实现与扩展新功能。

```mermaid
classDiagram
class UserController
class RoleController
class MemoryController
class MemorySessionController
class UserBizService
class RoleService
class MemoryBizService
class MemorySessionService
class UserService
class RoleService
class MemoryService
class MemorySessionProvider
class UserProvider
class RoleMapper
class UserDTO
class Role
class MemoryItemDTO
class MemoryItem
class MemorySessionDTO
class MemoryMessageDTO
class MemorySession
class MemoryMessage
UserController --> UserBizService : "依赖"
RoleController --> RoleService : "依赖"
MemoryController --> MemoryBizService : "依赖"
MemorySessionController --> MemorySessionService : "依赖"
UserBizService --> UserService : "实现"
RoleService --> RoleMapper : "实现"
MemoryBizService --> MemoryService : "实现"
MemorySessionService --> MemorySessionProvider : "实现"
UserService --> UserProvider : "依赖"
RoleMapper --> Role : "返回/保存"
MemoryService --> MemoryProvider : "依赖"
MemorySessionProvider --> MemorySessionDTO : "返回/保存"
MemorySessionProvider --> MemoryMessageDTO : "返回/保存"
MemorySessionDTO --> MemorySession : "映射"
MemoryMessageDTO --> MemoryMessage : "映射"
UserDTO --> User : "映射"
MemoryItemDTO --> MemoryItem : "映射"
```

**图表来源**
- [RoleController.java:16-20](file://backend/api/src/main/java/com/harness/api/controller/RoleController.java#L16-L20)
- [MemorySessionController.java:17-21](file://backend/api/src/main/java/com/harness/api/controller/MemorySessionController.java#L17-L21)
- [RoleService.java:14-18](file://backend/business/src/main/java/com/harness/business/service/RoleService.java#L14-L18)
- [MemorySessionService.java:21-27](file://backend/business/src/main/java/com/harness/business/service/MemorySessionService.java#L21-L27)
- [RoleMapper.java:12-29](file://backend/domain/src/main/java/com/harness/domain/mapper/RoleMapper.java#L12-L29)
- [MemorySessionProvider.java:15-35](file://backend/component-memory/src/main/java/com/harness/component/memory/interfaces/MemorySessionProvider.java#L15-L35)

## 性能与可扩展性
- 分层架构利于缓存与异步化改造（如在组件层引入缓存或消息队列）。
- 建议对高频查询增加分页与索引优化。
- 数据库连接池与 SQL 日志可按需开启，便于诊断慢查询。

## 故障排查指南
- 前端统一错误拦截：Axios 拦截器在响应错误时打印日志并透出错误，便于定位问题。
- 后端数据库连接：确认 application.yml 中的 JDBC URL、用户名与密码正确。
- 常见问题定位步骤：
  - 检查控制器是否正确映射到业务服务
  - 核对请求体 JSON 结构与 DTO 字段一致
  - 查看数据库连接与表结构是否匹配实体定义

**章节来源**
- [http.ts:5-11](file://web/src/infra/http.ts#L5-L11)
- [application.yml:5-9](file://backend/api/src/main/resources/application.yml#L5-L9)

## 结论
本 API 文档梳理了用户、角色与记忆三大模块的完整接口清单与数据模型，明确了各层职责与调用链路。建议在生产环境中补充鉴权、限流、审计与监控能力，并持续通过单元与集成测试保障稳定性。

## 附录：API规范与示例

### 通用约定
- 基础地址：/api（由前端客户端统一设置）
- 时间戳：Long（毫秒级时间戳）
- 成功响应：标准 2xx；删除成功返回 204 No Content
- 错误响应：4xx/5xx，建议携带错误码与简要描述（当前拦截器会输出错误日志）

### 用户管理接口
- 列表查询
  - 方法：GET
  - 路径：/api/users
  - 请求：无
  - 响应：数组，元素为用户对象
- 单个查询
  - 方法：GET
  - 路径：/api/users/{id}
  - 路径参数：id（Long）
  - 响应：用户对象
- 创建
  - 方法：POST
  - 路径：/api/users
  - 请求体：用户对象（不含 id）
  - 响应：用户对象（含 id）
- 更新
  - 方法：PUT
  - 路径：/api/users/{id}
  - 路径参数：id（Long）
  - 请求体：用户对象（部分字段可选）
  - 响应：用户对象
- 删除
  - 方法：DELETE
  - 路径：/api/users/{id}
  - 路径参数：id（Long）
  - 响应：无内容（204）

**章节来源**
- [UserController.java:19-42](file://backend/api/src/main/java/com/harness/api/controller/UserController.java#L19-L42)
- [UserDTO.java:3-28](file://backend/component-user/src/main/java/com/harness/component/user/interfaces/dto/UserDTO.java#L3-L28)

### 角色管理接口
- 列表查询
  - 方法：GET
  - 路径：/api/roles
  - 请求：无
  - 响应：数组，元素为角色对象
- 单个查询
  - 方法：GET
  - 路径：/api/roles/{id}
  - 路径参数：id（Long）
  - 响应：角色对象
- 创建
  - 方法：POST
  - 路径：/api/roles
  - 请求体：角色对象（不含 id）
  - 响应：角色对象（含 id）
- 更新
  - 方法：PUT
  - 路径：/api/roles/{id}
  - 路径参数：id（Long）
  - 请求体：角色对象（部分字段可选）
  - 响应：角色对象
- 删除
  - 方法：DELETE
  - 路径：/api/roles/{id}
  - 路径参数：id（Long）
  - 响应：无内容（204）

**章节来源**
- [RoleController.java:22-45](file://backend/api/src/main/java/com/harness/api/controller/RoleController.java#L22-L45)
- [Role.java:6-27](file://backend/domain/src/main/java/com/harness/domain/entity/Role.java#L6-L27)

### 记忆管理接口
- 列表查询
  - 方法：GET
  - 路径：/api/memory-items
  - 请求：无
  - 响应：数组，元素为记忆项对象
- 单个查询
  - 方法：GET
  - 路径：/api/memory-items/{id}
  - 路径参数：id（Long）
  - 响应：记忆项对象
- 创建
  - 方法：POST
  - 路径：/api/memory-items
  - 请求体：记忆项对象（不含 id）
  - 响应：记忆项对象（含 id）
- 更新
  - 方法：PUT
  - 路径：/api/memory-items/{id}
  - 路径参数：id（Long）
  - 请求体：记忆项对象（部分字段可选）
  - 响应：记忆项对象
- 删除
  - 方法：DELETE
  - 路径：/api/memory-items/{id}
  - 路径参数：id（Long）
  - 响应：无内容（204）

**章节来源**
- [MemoryController.java:19-42](file://backend/api/src/main/java/com/harness/api/controller/MemoryController.java#L19-L42)
- [MemoryItemDTO.java:3-28](file://backend/component-memory/src/main/java/com/harness/component/memory/interfaces/dto/MemoryItemDTO.java#L3-L28)

### 记忆会话管理接口
- 列表查询
  - 方法：GET
  - 路径：/api/memory-sessions
  - 请求：无
  - 响应：数组，元素为记忆会话对象
- 单个查询
  - 方法：GET
  - 路径：/api/memory-sessions/{id}
  - 路径参数：id（Long）
  - 响应：记忆会话对象
- 创建
  - 方法：POST
  - 路径：/api/memory-sessions
  - 请求体：记忆会话对象（不含 id）
  - 响应：记忆会话对象（含 id）
- 关闭会话
  - 方法：PUT
  - 路径：/api/memory-sessions/{id}/close
  - 路径参数：id（Long）
  - 响应：记忆会话对象（状态设为 CLOSED）
- 删除
  - 方法：DELETE
  - 路径：/api/memory-sessions/{id}
  - 路径参数：id（Long）
  - 响应：无内容（204）

消息管理接口
- 获取消息列表
  - 方法：GET
  - 路径：/api/memory-sessions/{id}/messages
  - 路径参数：id（Long）
  - 响应：数组，元素为消息对象
- 添加消息
  - 方法：POST
  - 路径：/api/memory-sessions/{id}/messages
  - 路径参数：id（Long）
  - 请求体：消息对象
  - 响应：消息对象（包含序列号）
- 删除消息
  - 方法：DELETE
  - 路径：/api/memory-sessions/{id}/messages/{msgId}
  - 路径参数：id（Long）、msgId（Long）
  - 响应：无内容（204）
- 清空消息
  - 方法：DELETE
  - 路径：/api/memory-sessions/{id}/messages
  - 路径参数：id（Long）
  - 响应：无内容（204）

**章节来源**
- [MemorySessionController.java:23-66](file://backend/api/src/main/java/com/harness/api/controller/MemorySessionController.java#L23-L66)
- [MemorySessionDTO.java:7-32](file://backend/component-memory/src/main/java/com/harness/component/memory/interfaces/dto/MemorySessionDTO.java#L7-L32)
- [MemoryMessageDTO.java:7-36](file://backend/component-memory/src/main/java/com/harness/component/memory/interfaces/dto/MemoryMessageDTO.java#L7-L36)

### 数据模型说明
- 用户对象（UserDTO）
  - 字段：id、username、email、avatar、createdAt、updatedAt
  - 类型：Long、String、String、String、Long、Long
- 角色对象（Role）
  - 字段：id、name、description、createdAt、updatedAt
  - 类型：Long、String、String、Long、Long
- 记忆项对象（MemoryItemDTO）
  - 字段：id、title、content、tags、createdAt、updatedAt
  - 类型：Long、String、String、String、Long、Long
- 记忆会话对象（MemorySessionDTO）
  - 字段：id、userId、title、status、createdAt、updatedAt
  - 类型：Long、Long、String、String、Long、Long
- 记忆消息对象（MemoryMessageDTO）
  - 字段：id、sessionId、role、content、metadata、sequenceNo、createdAt
  - 类型：Long、Long、String、String、String、Integer、Long

**章节来源**
- [UserDTO.java:3-28](file://backend/component-user/src/main/java/com/harness/component/user/interfaces/dto/UserDTO.java#L3-L28)
- [Role.java:6-27](file://backend/domain/src/main/java/com/harness/domain/entity/Role.java#L6-L27)
- [MemoryItemDTO.java:3-28](file://backend/component-memory/src/main/java/com/harness/component/memory/interfaces/dto/MemoryItemDTO.java#L3-L28)
- [MemorySessionDTO.java:7-32](file://backend/component-memory/src/main/java/com/harness/component/memory/interfaces/dto/MemorySessionDTO.java#L7-L32)
- [MemoryMessageDTO.java:7-36](file://backend/component-memory/src/main/java/com/harness/component/memory/interfaces/dto/MemoryMessageDTO.java#L7-L36)

### 认证机制
- 当前代码未体现显式的认证与授权逻辑。建议在网关或控制器层引入 Spring Security/JWT 或 Session 机制，并在拦截器中校验令牌与权限。

### 错误处理与状态码
- 前端拦截器会在网络错误时输出日志并拒绝 Promise，便于上层捕获与提示。
- 建议后端统一异常处理器，返回标准化错误响应（包含错误码、消息与可选详情）。

**章节来源**
- [http.ts:5-11](file://web/src/infra/http.ts#L5-L11)

### 版本控制与兼容性
- 当前未启用显式 API 版本号（如 /api/v1）。建议采用路径前缀或请求头进行版本管理，并保持向后兼容策略（新增字段默认可选、不破坏旧客户端解析）。

### 速率限制与安全
- 建议在网关或过滤器中实现基于 IP/Key 的限流策略，防止滥用。
- 生产环境必须启用 HTTPS、参数校验与输入净化，避免 SQL 注入与 XSS。

### 测试工具与调试技巧
- 前端调用参考：使用 userService、roleService、memoryService 与 memorySessionService 封装的 CRUD 方法，观察 /api 前缀下的实际请求。
- 后端调试：结合日志与断点验证控制器 → 业务服务 → 组件服务 → Provider 的调用链路；检查 DTO 与实体映射是否一致。

**章节来源**
- [userService.ts:12-18](file://web/src/service/userService.ts#L12-L18)
- [memoryService.ts:12-18](file://web/src/service/memoryService.ts#L12-L18)
- [memorySessionService.ts:24-51](file://web/src/service/memorySessionService.ts#L24-L51)