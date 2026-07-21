---
kind: error_handling
name: 基于规则引擎的 Java 异常处理规范
category: error_handling
scope:
    - '**'
source_files:
    - .qoder/rules/java-exception.mdc
    - web/src/infra/http.ts
    - backend/api/src/main/java/com/harness/api/controller/UserController.java
    - backend/business/src/main/java/com/harness/business/service/UserService.java
---

## 1. 系统与方法
该仓库采用**声明式规则驱动**的错误处理方式。核心逻辑并非通过代码实现（如全局异常处理器），而是通过 `.qoder/rules/java-exception.mdc` 文件定义了一套严格的开发契约。后端基于 Spring Boot，前端基于 React/Axios。

## 2. 关键文件与包
- **`.qoder/rules/java-exception.mdc`**: 定义了后端异常处理的架构标准，包括 `@RestControllerAdvice` 的使用、异常类型与 HTTP 状态码的映射关系。
- **`web/src/infra/http.ts`**: 前端唯一的错误拦截点，使用 Axios 响应拦截器捕获 API 错误并打印日志。
- **`backend/api/src/main/java/com/harness/api/controller/`**: Controller 层代码目前遵循“零 try-catch”原则，直接将业务逻辑委托给 Service 层。

## 3. 架构与约定
- **分层职责**：
  - **Controller 层**：禁止出现 `try-catch` 块，所有异常向上抛出。
  - **Business/Service 层**：负责抛出业务相关的异常（如 `IllegalArgumentException`, `ResourceNotFoundException`）。
  - **全局处理**：规范要求使用 `@RestControllerAdvice` 统一捕获异常，并转换为统一的 JSON 格式 `{ "code": xxx, "message": "xxx" }`。
- **状态码映射**：
  - `400 Bad Request`: 参数校验失败 (`IllegalArgumentException`)
  - `404 Not Found`: 资源不存在 (`ResourceNotFoundException`)
  - `500 Internal Server Error`: 未知错误 (`RuntimeException`)
- **前端策略**：在 `http.ts` 中通过拦截器统一记录 `API Error`，并将 Promise 拒绝（reject）传递给调用方。

## 4. 开发者应遵循的规则
- **后端**：严禁在 Controller 中手动捕获异常；Service 层应根据业务场景选择合适的异常类型抛出；需实现规范中要求的全局异常处理器（目前代码中尚未发现具体实现类）。
- **前端**：利用 `http.ts` 的拦截器进行统一的错误日志记录，并在 UI 组件中处理具体的错误提示逻辑。
- **一致性**：所有新增模块必须遵守 `.qoder/rules` 中定义的异常映射表，确保前后端交互的错误格式统一。