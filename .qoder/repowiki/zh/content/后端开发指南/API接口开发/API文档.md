# API文档

<cite>
**本文引用的文件**   
- [README.md](file://README.md)
- [pom.xml](file://backend/pom.xml)
- [application.yml](file://backend/api/src/main/resources/application.yml)
- [ScaffoldApplication.java](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java)
- [ApiResponse.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java)
- [GlobalExceptionHandler.java](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java)
- [ApiRequestException.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java)
- [Result.java](file://backend/framework/src/main/java/com/scaffold/framework/Result.java)
- [BaseEntity.java](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java)
- [PageQuery.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)
- [PageResult.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)
- [http.ts](file://web/src/infra/http.ts)
- [DashboardPage.tsx](file://web/src/ui/pages/DashboardPage.tsx)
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
本指南面向后端与前端团队，提供在该项目中集成、管理与维护API文档的完整方案。目标包括：
- 使用Swagger/OpenAPI进行接口描述与在线测试
- 通过注解规范生成高质量文档
- 实现文档版本管理、分组与安全认证说明
- 配置示例数据、离线文档导出与部署访问控制
- 建立质量检查与自动化更新策略，提升团队协作效率

## 项目结构
本项目采用前后端分离的多模块Maven工程，后端包含api、framework、domain等模块；前端为独立Vite应用。当前仓库未直接包含OpenAPI/Swagger相关配置文件或注解，但提供了统一的响应体与异常处理基础能力，适合在此基础上扩展文档体系。

```mermaid
graph TB
subgraph "后端"
A["api 模块<br/>控制器/通用响应/异常"] --> B["framework 模块<br/>统一结果封装"]
A --> C["domain 模块<br/>分页/实体基类"]
end
subgraph "前端"
D["web 模块<br/>HTTP客户端/页面"]
end
D --> A
```

**图表来源** 
- [ScaffoldApplication.java](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java)
- [application.yml](file://backend/api/src/main/resources/application.yml)
- [pom.xml](file://backend/pom.xml)

**章节来源**
- [README.md](file://README.md)
- [pom.xml](file://backend/pom.xml)
- [application.yml](file://backend/api/src/main/resources/application.yml)
- [ScaffoldApplication.java](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java)

## 核心组件
- 统一响应体与错误码
  - 后端已定义通用响应对象与全局异常处理器，便于文档中对返回结构进行标准化描述。
- 领域模型与分页
  - 提供分页查询与结果封装类型，可作为文档中的请求/响应示例基础。
- 前端HTTP客户端
  - 提供统一的HTTP调用封装，便于在文档中给出前端调用示例。

**章节来源**
- [ApiResponse.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java)
- [GlobalExceptionHandler.java](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java)
- [ApiRequestException.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java)
- [Result.java](file://backend/framework/src/main/java/com/scaffold/framework/Result.java)
- [BaseEntity.java](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java)
- [PageQuery.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)
- [PageResult.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)
- [http.ts](file://web/src/infra/http.ts)

## 架构总览
下图展示“代码→文档→在线调试”的整体流程：在后端引入OpenAPI/Swagger依赖并启用配置后，启动时扫描注解生成OpenAPI JSON/YAML；前端可通过内置UI在线调试；同时支持导出离线文档供发布与归档。

```mermaid
sequenceDiagram
participant Dev as "开发者"
participant Backend as "后端服务"
participant OpenAPI as "OpenAPI/Swagger"
participant UI as "在线文档界面"
participant Client as "前端/第三方客户端"
Dev->>Backend : 编写控制器与注解
Backend->>OpenAPI : 启动时扫描注解生成描述
OpenAPI-->>Backend : 暴露 /v3/api-docs 等端点
Client->>Backend : 访问 /swagger-ui.html
Backend-->>Client : 渲染在线文档与测试界面
Dev->>Backend : 构建时导出离线文档
Backend-->>Dev : 生成静态HTML/PDF
```

[本节为概念性流程图，不直接映射具体源码文件]

## 详细组件分析

### 统一响应与异常（用于文档示例）
- 统一响应体
  - 建议将统一响应结构作为所有接口的返回模型，并在文档中明确字段含义与示例值。
- 全局异常处理
  - 通过全局异常处理器将业务异常转换为标准响应，确保文档中的错误码与消息一致。
- 自定义请求异常
  - 针对参数校验失败等场景抛出结构化异常，便于文档中列举常见错误场景。

```mermaid
classDiagram
class ApiResponse {
+code
+message
+data
}
class GlobalExceptionHandler {
+handleException()
}
class ApiRequestException {
+code
+message
}
class Result {
+success(data)
+error(code, message)
}
class PageQuery {
+pageNo
+pageSize
}
class PageResult {
+list
+total
}
class BaseEntity {
+id
+createTime
+updateTime
}
GlobalExceptionHandler --> ApiResponse : "构造响应"
GlobalExceptionHandler --> ApiRequestException : "捕获异常"
PageResult --> PageQuery : "基于分页查询"
PageResult --> BaseEntity : "承载实体列表"
```

**图表来源** 
- [ApiResponse.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java)
- [GlobalExceptionHandler.java](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java)
- [ApiRequestException.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java)
- [Result.java](file://backend/framework/src/main/java/com/scaffold/framework/Result.java)
- [PageQuery.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)
- [PageResult.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)
- [BaseEntity.java](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java)

**章节来源**
- [ApiResponse.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java)
- [GlobalExceptionHandler.java](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java)
- [ApiRequestException.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiRequestException.java)
- [Result.java](file://backend/framework/src/main/java/com/scaffold/framework/Result.java)
- [PageQuery.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)
- [PageResult.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)
- [BaseEntity.java](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java)

### 前端HTTP客户端（用于文档示例）
- 统一HTTP封装
  - 建议在文档中给出前端调用示例，包括请求头、鉴权令牌传递、错误处理等。
- 页面集成
  - 页面组件可直接使用该客户端发起请求，便于演示真实调用路径。

```mermaid
flowchart TD
Start(["发起请求"]) --> BuildReq["组装请求参数/头"]
BuildReq --> Send["发送HTTP请求"]
Send --> Resp{"响应成功?"}
Resp --> |是| Parse["解析统一响应体"]
Resp --> |否| HandleErr["根据状态码/错误码处理"]
Parse --> Done(["完成"])
HandleErr --> Done
```

**图表来源** 
- [http.ts](file://web/src/infra/http.ts)
- [DashboardPage.tsx](file://web/src/ui/pages/DashboardPage.tsx)

**章节来源**
- [http.ts](file://web/src/infra/http.ts)
- [DashboardPage.tsx](file://web/src/ui/pages/DashboardPage.tsx)

## 依赖分析
- 后端模块关系
  - api 模块依赖 framework 与 domain，形成“表现层→框架层→领域层”的清晰分层。
- 文档相关依赖
  - 当前仓库未显式包含OpenAPI/Swagger依赖声明，需在api模块中添加相应依赖以启用文档功能。

```mermaid
graph LR
API["api 模块"] --> FW["framework 模块"]
API --> DOM["domain 模块"]
FW --> DOM
```

**图表来源** 
- [pom.xml](file://backend/pom.xml)

**章节来源**
- [pom.xml](file://backend/pom.xml)

## 性能考虑
- 文档生成时机
  - 建议在启动阶段一次性生成OpenAPI描述，避免每次请求重复计算。
- 在线文档访问
  - 对在线文档端点进行缓存与限流，防止频繁刷新造成额外开销。
- 离线文档导出
  - 在CI流水线中按需导出，减少本地构建压力。

[本节为通用指导，不直接分析具体文件]

## 故障排查指南
- 常见问题定位
  - 确认应用是否成功启动并暴露文档端点。
  - 检查全局异常处理器是否正确将异常转为统一响应。
  - 核对前端HTTP客户端的错误分支是否覆盖网络与业务错误。
- 快速验证步骤
  - 访问在线文档界面，尝试调用一个简单接口，观察响应是否符合统一响应结构。
  - 若出现跨域问题，检查服务端CORS配置与前端请求头设置。

**章节来源**
- [GlobalExceptionHandler.java](file://backend/api/src/main/java/com/scaffold/api/common/GlobalExceptionHandler.java)
- [ApiResponse.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java)
- [http.ts](file://web/src/infra/http.ts)

## 结论
本项目具备良好的分层结构与统一响应/异常基础，适合在此之上集成OpenAPI/Swagger，形成“注解驱动→自动文档→在线调试→离线导出”的闭环。建议尽快补齐文档依赖与配置，完善注解规范与示例数据，并通过CI实现自动化质量检查与文档发布。

[本节为总结性内容，不直接分析具体文件]

## 附录

### 一、集成与配置清单（建议）
- 添加OpenAPI/Swagger依赖
  - 在api模块中添加对应依赖，以便启动时扫描注解生成文档。
- 启用文档端点
  - 在应用配置文件中开启文档端点与UI访问开关。
- 基础信息配置
  - 设置标题、版本、描述、联系人、许可证等元信息。
- 安全认证说明
  - 在文档中声明认证方式（如Bearer Token），并提供获取令牌的接口说明。
- 分组管理
  - 按业务域划分接口组，便于不同团队查阅与维护。
- 示例数据
  - 为关键请求/响应提供示例值，提升可读性与可测试性。

[本节为操作指引，不直接分析具体文件]

### 二、注解使用规范（建议）
- 接口级注解
  - 为每个控制器方法标注路径、方法、摘要、标签等信息。
- 参数级注解
  - 对路径参数、查询参数、请求体字段进行必填、格式、范围等约束说明。
- 响应级注解
  - 标注成功与失败响应结构，结合统一响应体进行描述。
- 安全注解
  - 标注需要认证的接口及所需权限范围。

[本节为规范建议，不直接分析具体文件]

### 三、在线测试与示例数据
- 在线测试
  - 通过在线文档界面直接发起请求，验证接口行为与文档一致性。
- 示例数据
  - 在文档中提供典型请求与响应样例，帮助前端与联调方快速上手。

[本节为操作建议，不直接分析具体文件]

### 四、文档版本管理
- 版本策略
  - 采用语义化版本号，重大变更升级主版本，兼容增强升级次版本，修复缺陷升级修订号。
- 多版本并存
  - 在文档中保留历史版本入口，便于回溯与迁移。
- 变更日志
  - 与代码提交关联，记录接口新增、废弃与破坏性变更。

[本节为管理建议，不直接分析具体文件]

### 五、离线文档生成与部署
- 生成方式
  - 在构建阶段导出静态HTML或PDF，纳入制品库。
- 部署策略
  - 将离线文档部署至内部站点或CDN，设置访问控制与过期策略。
- 访问控制
  - 对文档站点进行鉴权，限制外部访问。

[本节为部署建议，不直接分析具体文件]

### 六、质量检查与自动化更新
- 质量检查
  - 在CI中加入文档完整性检查（如必填注解缺失告警）。
- 自动化更新
  - 合并到主干后自动生成并推送最新文档，通知相关人员。
- 回归验证
  - 结合契约测试或冒烟用例，确保文档与实际接口一致。

[本节为流程建议，不直接分析具体文件]

### 七、团队协作规范
- 角色分工
  - 后端负责接口注解与示例数据，前端负责调用示例与联调反馈。
- 评审机制
  - 接口变更需附带文档变更说明，经评审后方可合入。
- 沟通渠道
  - 使用统一工单或群组同步文档问题与排期。

[本节为协作建议，不直接分析具体文件]