# HTTP客户端封装

<cite>
**本文引用的文件**   
- [http.ts](file://web/src/infra/http.ts)
- [package.json](file://web/package.json)
- [tsconfig.json](file://web/tsconfig.json)
- [vite.config.ts](file://web/vite.config.ts)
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
本文件围绕前端HTTP客户端封装实现进行系统化说明，重点覆盖以下方面：
- axios实例配置、基础URL设置、请求头配置与超时处理
- 拦截器注册机制、请求预处理、响应数据转换流程
- 类型安全设计、泛型使用与接口定义规范
- API服务层创建模式（GET、POST、PUT、DELETE）
- 常见问题定位与优化建议

## 项目结构
本项目为前后端分离的脚手架工程。HTTP客户端封装位于前端模块中，相关文件如下：
- web/src/infra/http.ts：HTTP客户端封装实现
- web/package.json：前端依赖声明（包含axios等）
- web/tsconfig.json：TypeScript编译配置
- web/vite.config.ts：Vite构建配置（含代理等网络相关设置）

```mermaid
graph TB
subgraph "前端"
A["应用入口<br/>App.tsx / main.tsx"]
B["HTTP客户端封装<br/>web/src/infra/http.ts"]
C["API服务层<br/>service/* (待实现)"]
D["UI组件与页面<br/>ui/*"]
E["构建配置<br/>vite.config.ts"]
F["TS配置<br/>tsconfig.json"]
G["依赖清单<br/>package.json"]
end
A --> C
C --> B
B --> G
B --> E
B --> F
D --> C
```

图表来源
- [http.ts](file://web/src/infra/http.ts)
- [package.json](file://web/package.json)
- [tsconfig.json](file://web/tsconfig.json)
- [vite.config.ts](file://web/vite.config.ts)

章节来源
- [http.ts](file://web/src/infra/http.ts)
- [package.json](file://web/package.json)
- [tsconfig.json](file://web/tsconfig.json)
- [vite.config.ts](file://web/vite.config.ts)

## 核心组件
本节聚焦HTTP客户端封装的核心能力与职责边界：
- axios实例化与默认配置：基础URL、超时、Content-Type、Accept等
- 拦截器体系：请求拦截（鉴权、日志、参数标准化）、响应拦截（统一错误码处理、数据解包）
- 类型安全：基于TypeScript的泛型返回、请求/响应类型约束
- 方法封装：提供GET、POST、PUT、DELETE等便捷方法，屏蔽底层差异

章节来源
- [http.ts](file://web/src/infra/http.ts)

## 架构总览
下图展示了从业务调用到网络请求的整体流程，包括拦截器链与类型流转。

```mermaid
sequenceDiagram
participant UI as "UI/页面"
participant Service as "API服务层"
participant Client as "HTTP客户端(http.ts)"
participant Axios as "Axios实例"
participant Server as "后端服务"
UI->>Service : 调用API方法(带类型参数)
Service->>Client : 发起请求(GET/POST/PUT/DELETE)
Client->>Axios : 进入请求拦截器链
Axios-->>Client : 返回响应对象
Client->>Client : 响应拦截器处理(解包/错误码校验)
Client-->>Service : 返回强类型结果
Service-->>UI : 渲染或继续业务逻辑
```

图表来源
- [http.ts](file://web/src/infra/http.ts)

## 详细组件分析

### HTTP客户端实例与默认配置
- 基础URL设置：通过实例配置项统一指定，便于多环境切换
- 超时处理：设置请求超时时间，避免长时间挂起
- 请求头配置：默认Content-Type、Accept等；支持在请求级覆盖
- 取消与重试：可结合AbortController或第三方库实现（按需扩展）

章节来源
- [http.ts](file://web/src/infra/http.ts)

### 拦截器注册机制
- 请求拦截器
  - 鉴权注入：自动附加Token或会话标识
  - 参数标准化：序列化查询参数、表单数据、JSON体
  - 日志与追踪：记录请求路径、耗时、关键上下文
- 响应拦截器
  - 状态码校验：对非2xx进行统一错误处理
  - 数据解包：将服务端统一包装结构转换为业务数据
  - 错误映射：将业务错误码映射为用户可读提示

```mermaid
flowchart TD
Start(["进入请求拦截器"]) --> Auth["注入鉴权信息"]
Auth --> Normalize["参数标准化/序列化"]
Normalize --> LogReq["记录请求日志"]
LogReq --> Next["交由Axios发送请求"]
Next --> RespIntercept["进入响应拦截器"]
RespIntercept --> CheckCode{"状态码是否成功?"}
CheckCode --> |否| MapErr["错误码映射/提示"]
CheckCode --> |是| Unwrap["解包业务数据"]
MapErr --> ThrowErr["抛出异常/拒绝Promise"]
Unwrap --> ReturnData["返回强类型数据"]
```

图表来源
- [http.ts](file://web/src/infra/http.ts)

章节来源
- [http.ts](file://web/src/infra/http.ts)

### 类型安全设计与泛型使用
- 统一响应模型：定义通用响应结构（如code、message、data），并通过泛型约束data字段类型
- 方法签名：为GET/POST/PUT/DELETE等方法提供泛型参数，确保入参与出参的类型一致性
- 可选参数：对headers、params、data等采用可选与联合类型，提升易用性与安全性
- 错误类型：定义错误对象结构，便于上层统一处理

```mermaid
classDiagram
class ApiResponse~T~ {
+number code
+string message
+T data
}
class RequestConfig {
+string url
+object params
+object data
+object headers
+number timeout
}
class HttpClient {
+get<T>(url, config) Promise~ApiResponse~T~~
+post<T>(url, data, config) Promise~ApiResponse~T~~
+put<T>(url, data, config) Promise~ApiResponse~T~~
+delete<T>(url, config) Promise~ApiResponse~T~~
}
HttpClient --> ApiResponse : "返回"
```

图表来源
- [http.ts](file://web/src/infra/http.ts)

章节来源
- [http.ts](file://web/src/infra/http.ts)

### API服务层创建模式（示例指引）
- 目标：将具体业务接口按领域或服务维度组织，对外暴露强类型方法
- 推荐做法
  - 每个服务文件对应一个业务域，集中管理该域的API方法
  - 使用HTTP客户端提供的GET/POST/PUT/DELETE方法，传入类型参数
  - 对公共参数（如分页、排序）抽取为工具函数或配置对象
  - 对错误处理策略在服务层统一约定（如抛出业务异常或返回Result）

章节来源
- [http.ts](file://web/src/infra/http.ts)

## 依赖分析
- 运行时依赖
  - axios：HTTP客户端核心库
  - TypeScript：类型系统与编译时检查
- 构建期依赖
  - vite：开发与构建工具，可配置代理以解决开发环境跨域问题
- 配置文件
  - package.json：声明axios版本与脚本命令
  - tsconfig.json：启用严格类型检查、模块解析等
  - vite.config.ts：代理规则、环境变量注入等

```mermaid
graph LR
Pkg["package.json"] --> Axios["axios"]
TS["tsconfig.json"] --> TypeCheck["类型检查"]
Vite["vite.config.ts"] --> Proxy["开发代理"]
Http["http.ts"] --> Axios
Http --> TS
Http --> Vite
```

图表来源
- [package.json](file://web/package.json)
- [tsconfig.json](file://web/tsconfig.json)
- [vite.config.ts](file://web/vite.config.ts)
- [http.ts](file://web/src/infra/http.ts)

章节来源
- [package.json](file://web/package.json)
- [tsconfig.json](file://web/tsconfig.json)
- [vite.config.ts](file://web/vite.config.ts)
- [http.ts](file://web/src/infra/http.ts)

## 性能考虑
- 连接与超时
  - 合理设置超时时间，避免资源长期占用
  - 复用axios实例以减少重复初始化开销
- 缓存与去重
  - 对幂等GET请求可引入内存缓存或请求去重策略
- 并发控制
  - 对批量请求进行限流或合并，降低服务器压力
- 传输优化
  - 压缩与分片上传（大文件场景）
  - 按需加载与懒请求，减少首屏负担

[本节为通用指导，不直接分析具体文件]

## 故障排查指南
- 常见错误
  - 网络错误：超时、DNS解析失败、CORS限制
  - 业务错误：非2xx状态码、业务错误码未处理
  - 类型错误：入参/出参类型不匹配导致编译时报错
- 定位步骤
  - 开启请求/响应日志，核对URL、Headers、Body
  - 检查拦截器链顺序与返回值，确认数据解包是否正确
  - 使用浏览器开发者工具查看Network面板，对比预期与真实请求
  - 校验TypeScript类型定义与服务端契约的一致性
- 修复建议
  - 统一错误码映射与用户提示
  - 增加重试与退避策略（针对瞬时错误）
  - 完善单元测试与集成测试用例

章节来源
- [http.ts](file://web/src/infra/http.ts)

## 结论
通过对HTTP客户端的系统化封装，实现了统一的实例配置、拦截器链、类型安全与方法抽象，显著提升了前端的网络访问一致性与可维护性。配合完善的API服务层组织方式，可在复杂项目中保持清晰的职责边界与稳定的演进能力。

[本节为总结性内容，不直接分析具体文件]

## 附录
- 最佳实践清单
  - 明确基础URL与环境变量管理
  - 统一错误处理与用户提示策略
  - 严格类型定义与契约对齐
  - 合理的超时与重试策略
  - 完善的日志与监控埋点
- 参考文件
  - [http.ts](file://web/src/infra/http.ts)
  - [package.json](file://web/package.json)
  - [tsconfig.json](file://web/tsconfig.json)
  - [vite.config.ts](file://web/vite.config.ts)