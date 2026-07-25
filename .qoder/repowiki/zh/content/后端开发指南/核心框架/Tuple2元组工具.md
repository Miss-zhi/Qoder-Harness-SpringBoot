# Tuple2元组工具

<cite>
**本文档引用的文件**   
- [Tuple2.java](file://backend/framework/src/main/java/com/scaffold/framework/truple/Tuple2.java)
- [Result.java](file://backend/framework/src/main/java/com/scaffold/framework/Result.java)
- [ApiResponse.java](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java)
- [PageResult.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)
- [ScaffoldApplication.java](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java)
</cite>

## 目录
1. [简介](#简介)
2. [项目结构](#项目结构)
3. [核心组件](#核心组件)
4. [架构总览](#架构总览)
5. [详细组件分析](#详细组件分析)
6. [依赖关系分析](#依赖关系分析)
7. [性能考量](#性能考量)
8. [故障排查指南](#故障排查指南)
9. [结论](#结论)
10. [附录](#附录)

## 简介
本文件围绕 Tuple2<T1, T2> 泛型元组工具类，系统阐述其设计目的、使用场景与最佳实践。Tuple2 用于在方法间传递“成对”的数据（如键值对、统计结果、分页信息等），避免为简单数据组合频繁创建 DTO 类，从而提升开发效率并降低样板代码。文档同时给出与 Java Stream API 的集成思路、性能优化建议，以及何时选择 Tuple2 而非专用 DTO 的判断标准。

## 项目结构
本项目采用分层架构：API 层对外暴露接口，Domain 层承载领域模型与通用数据结构，Framework 层提供基础能力（如 Result、Tuple2）。Tuple2 位于 framework 模块的 truple 包中，作为轻量级数据载体被上层复用。

```mermaid
graph TB
subgraph "API 层"
API["api 模块"]
Resp["ApiResponse<T>"]
end
subgraph "Domain 层"
Domain["domain 模块"]
Page["PageResult<T>"]
end
subgraph "Framework 层"
FW["framework 模块"]
Res["Result<T>"]
Tup["Tuple2<T1,T2>"]
end
API --> FW
Domain --> FW
API --> Domain
```

图表来源
- [ScaffoldApplication.java:11-14](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java#L11-L14)
- [ApiResponse.java:1-37](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java#L1-L37)
- [PageResult.java:1-29](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java#L1-L29)
- [Result.java:1-28](file://backend/framework/src/main/java/com/scaffold/framework/Result.java#L1-L28)
- [Tuple2.java:1-31](file://backend/framework/src/main/java/com/scaffold/framework/truple/Tuple2.java#L1-L31)

章节来源
- [ScaffoldApplication.java:11-14](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java#L11-L14)

## 核心组件
- Tuple2<T1, T2>：不可变二元组，提供构造器与静态工厂 of(...)，以及 get1()/get2() 访问器；实现 equals/hashCode/toString，便于比较、集合操作与日志打印。
- Result<T>：统一响应封装，常用于服务内部或跨模块返回成功/失败状态与数据。
- ApiResponse<T>：对外 API 响应体，结构与 Result 类似，面向 HTTP 接口。
- PageResult<T>：分页结果封装，包含列表、总数、页码、页大小等字段。

章节来源
- [Tuple2.java:1-31](file://backend/framework/src/main/java/com/scaffold/framework/truple/Tuple2.java#L1-L31)
- [Result.java:1-28](file://backend/framework/src/main/java/com/scaffold/framework/Result.java#L1-L28)
- [ApiResponse.java:1-37](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java#L1-L37)
- [PageResult.java:1-29](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java#L1-L29)

## 架构总览
Tuple2 作为框架层的通用数据结构，可被 Domain 与 API 层共同使用，用于临时组合两个相关对象或值，减少 DTO 膨胀。典型用法包括：
- 方法返回“键+值”（如缓存 key-value）
- 聚合统计“指标A + 指标B”
- 分页查询“数据列表 + 总条数”
- 多源合并“主记录 + 附加信息”

```mermaid
classDiagram
class Tuple2~T1,T2~ {
-item1 : T1
-item2 : T2
+Tuple2(T1,T2)
+of(T1,T2) Tuple2~T1,T2~
+get1() T1
+get2() T2
+equals(Object) boolean
+hashCode() int
+toString() String
}
class Result~T~ {
-code : int
-message : String
-data : T
+success(T) Result~T~
+success() Result~T~
+error(int,String) Result~T~
+error(String) Result~T~
+getCode() int
+getMessage() String
+getData() T
}
class ApiResponse~T~ {
-code : int
-message : String
-data : T
+success(T) ApiResponse~T~
+success() ApiResponse~T~
+error(int,String) ApiResponse~T~
+error(String) ApiResponse~T~
+getCode() int
+getMessage() String
+getData() T
}
class PageResult~T~ {
-list : T[]
-total : long
-pageNo : int
-pageSize : int
+getList() T[]
+setList(T[]) void
+getTotal() long
+setTotal(long) void
+getPageNo() int
+setPageNo(int) void
+getPageSize() int
+setPageSize(int) void
+getTotalPages() int
}
Result~T~ --> Tuple2~T1,T2~ : "可作为 data 类型"
ApiResponse~T~ --> Tuple2~T1,T2~ : "可作为 data 类型"
PageResult~T~ --> Tuple2~T1,T2~ : "可作为 list 元素或包装"
```

图表来源
- [Tuple2.java:1-31](file://backend/framework/src/main/java/com/scaffold/framework/truple/Tuple2.java#L1-L31)
- [Result.java:1-28](file://backend/framework/src/main/java/com/scaffold/framework/Result.java#L1-L28)
- [ApiResponse.java:1-37](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java#L1-L37)
- [PageResult.java:1-29](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java#L1-L29)

## 详细组件分析

### Tuple2 设计与使用
- 设计要点
  - 不可变性：字段 final，保证线程安全与稳定性
  - 简洁 API：构造器与静态工厂 of(...) 两种创建方式
  - 访问器：get1()/get2() 语义清晰
  - 相等性：基于 item1/item2 的 equals/hashCode，支持集合去重与 Map 键
  - 可读性：toString 输出直观，便于日志与调试
- 适用场景
  - 方法返回两个强相关的值，且无需持久化或复杂行为
  - 临时组合数据用于中间计算或传输
  - 替代小型 DTO，减少样板代码
- 不适用场景
  - 需要序列化到外部系统（JSON/XML）且字段名需稳定映射
  - 需要扩展方法或业务约束
  - 需要版本演进与向后兼容的契约

```mermaid
flowchart TD
Start(["调用入口"]) --> Create["创建 Tuple2<br/>构造器 or of(...)"]
Create --> Use["使用 get1()/get2() 访问"]
Use --> Compare{"是否需要比较/去重?"}
Compare --> |是| Equals["使用 equals/hashCode"]
Compare --> |否| Next["继续业务处理"]
Equals --> Next
Next --> End(["结束"])
```

章节来源
- [Tuple2.java:1-31](file://backend/framework/src/main/java/com/scaffold/framework/truple/Tuple2.java#L1-L31)

### 与 Result/ApiResponse 的协作
- 将 Tuple2 作为 Result<T> 或 ApiResponse<T> 的 data 字段，实现“成功状态 + 成对数据”的统一返回
- 示例模式
  - 统计接口：data = Tuple2(计数, 平均值)
  - 查询接口：data = Tuple2(列表, 总数)
  - 校验接口：data = Tuple2(是否有效, 错误提示)

```mermaid
sequenceDiagram
participant Client as "客户端"
participant API as "Controller/Service"
participant FW as "Framework(Result/ApiResponse)"
participant TU as "Tuple2"
Client->>API : "请求统计/分页/校验"
API->>TU : "组装 Tuple2(item1,item2)"
API->>FW : "封装 Result.success(data) / ApiResponse.success(data)"
FW-->>Client : "统一响应体{code,message,data}"
```

章节来源
- [Result.java:1-28](file://backend/framework/src/main/java/com/scaffold/framework/Result.java#L1-L28)
- [ApiResponse.java:1-37](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java#L1-L37)
- [Tuple2.java:1-31](file://backend/framework/src/main/java/com/scaffold/framework/truple/Tuple2.java#L1-L31)

### 与 PageResult 的结合
- 当需要返回“列表 + 总数”时，可使用 PageResult<T>；若仅需“两值”组合，Tuple2 更轻量
- 常见组合
  - Tuple2<List<T>, Long> 表示“数据 + 总数”
  - 与 PageResult<T> 对比：后者字段更多（含 pageNo、pageSize），适合完整分页场景

章节来源
- [PageResult.java:1-29](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java#L1-L29)
- [Tuple2.java:1-31](file://backend/framework/src/main/java/com/scaffold/framework/truple/Tuple2.java#L1-L31)

### 与 Java Stream API 的集成
- 常用模式
  - 生成键值对：map(...).collect(Collectors.toMap(...)) 后转为 List<Tuple2>
  - 分组统计：groupingBy(...) 后提取 entrySet 为 Tuple2(key, value)
  - 过滤与转换：filter/map 后收集为 Tuple2 列表
- 注意事项
  - 保持 item1/item2 的类型一致性与空值安全
  - 避免在 Stream 中产生过多中间 Tuple2 对象，必要时复用或延迟构建

[本节为概念性说明，不直接分析具体文件]

## 依赖关系分析
- Tuple2 仅依赖 java.util.Objects，无其他第三方依赖，具备高内聚、低耦合特性
- 上层模块通过 Result/ApiResponse 统一封装，Tuple2 作为 data 类型自由组合

```mermaid
graph LR
Tuple2["Tuple2<T1,T2>"] --> Objects["java.util.Objects"]
Result["Result<T>"] --> Tuple2
ApiResponse["ApiResponse<T>"] --> Tuple2
PageResult["PageResult<T>"] --> Tuple2
```

图表来源
- [Tuple2.java:1-31](file://backend/framework/src/main/java/com/scaffold/framework/truple/Tuple2.java#L1-L31)
- [Result.java:1-28](file://backend/framework/src/main/java/com/scaffold/framework/Result.java#L1-L28)
- [ApiResponse.java:1-37](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java#L1-L37)
- [PageResult.java:1-29](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java#L1-L29)

章节来源
- [Tuple2.java:1-31](file://backend/framework/src/main/java/com/scaffold/framework/truple/Tuple2.java#L1-L31)

## 性能考量
- 对象开销：Tuple2 为轻量对象，适合高频创建；但极端热点路径仍应评估 GC 压力
- 不可变优势：线程安全，避免同步开销
- 集合操作：利用 equals/hashCode 进行去重、Map 键时需确保 item1/item2 的哈希稳定
- 流式处理：尽量在 map/collect 阶段一次性构建 Tuple2，减少中间对象
- 序列化：如需 JSON 序列化，注意字段命名与版本兼容性；必要时改用 DTO

[本节为通用指导，不直接分析具体文件]

## 故障排查指南
- 空指针异常
  - 检查 get1()/get2() 前是否判空，或在构建时避免 null
- 相等性不一致
  - 确认 item1/item2 的 equals/hashCode 实现符合预期（如自定义对象未重写导致误判）
- 序列化问题
  - 若通过 Result/ApiResponse 透传，确认目标端能正确解析 Tuple2 的字段
- 类型不匹配
  - 在泛型使用中确保 T1/T2 类型一致，避免隐式转换引发运行时错误

章节来源
- [Tuple2.java:1-31](file://backend/framework/src/main/java/com/scaffold/framework/truple/Tuple2.java#L1-L31)
- [Result.java:1-28](file://backend/framework/src/main/java/com/scaffold/framework/Result.java#L1-L28)
- [ApiResponse.java:1-37](file://backend/api/src/main/java/com/scaffold/api/common/ApiResponse.java#L1-L37)

## 结论
Tuple2 提供了简洁、不可变的二元数据组合能力，适用于方法间传递成对值的场景，能有效减少 DTO 膨胀与样板代码。结合 Result/ApiResponse 的统一响应封装，可在 API 与服务层之间高效传递复合数据。对于需要稳定契约、序列化或扩展行为的场景，仍建议使用专用 DTO。合理运用 Tuple2 与 Stream API，可在保证可读性的同时提升开发与运行效率。

[本节为总结性内容，不直接分析具体文件]

## 附录
- 快速参考
  - 创建：new Tuple2(a,b) 或 Tuple2.of(a,b)
  - 访问：tuple.get1(), tuple.get2()
  - 比较：tuple.equals(other), tuple.hashCode()
  - 日志：tuple.toString()
- 选型建议
  - 使用 Tuple2：临时组合、轻量传输、方法返回值
  - 使用 DTO：对外契约、持久化、复杂行为、版本演进

[本节为补充说明，不直接分析具体文件]