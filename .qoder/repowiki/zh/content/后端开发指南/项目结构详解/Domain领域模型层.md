# Domain领域模型层

<cite>
**本文引用的文件**   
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
7. [性能考量](#性能考量)
8. [故障排查指南](#故障排查指南)
9. [结论](#结论)
10. [附录](#附录)

## 简介
本章节聚焦于Domain领域模型层的核心设计，阐述领域驱动设计在该层的落地方式，重点说明基础实体类、分页查询与结果封装的设计模式与实现原理。同时给出领域模型的命名规范、字段定义标准、数据验证规则，以及DO对象与Mapper接口的映射关系和领域模型到数据库表的对应策略，并提供新领域实体的创建指南与数据访问模式建议。

## 项目结构
Domain层位于后端模块的domain子工程中，主要包含通用基础类型与领域实体目录：
- common：领域通用基础类型（基础实体、分页参数与分页结果）
- entity：具体业务领域实体
- extra/DO：数据对象（Data Object），用于持久化传输
- mapper：数据访问接口（MyBatis Mapper等）

```mermaid
graph TB
subgraph "Domain层"
Common["common<br/>基础类型"]
Entity["entity<br/>领域实体"]
DO["extra/DO<br/>数据对象"]
Mapper["mapper<br/>数据访问接口"]
end
Common --> Entity
Entity --> DO
Entity --> Mapper
```

图表来源
- [BaseEntity.java](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java)
- [PageQuery.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)
- [PageResult.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)

章节来源
- [BaseEntity.java](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java)
- [PageQuery.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)
- [PageResult.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)

## 核心组件
- BaseEntity：所有领域实体的基类，提供统一的标识、审计与状态字段，确保跨实体的共性能力一致。
- PageQuery：分页查询入参，统一页码、每页大小、排序与过滤条件，便于上层复用。
- PageResult：分页查询出参，封装当前页数据、总数、页码与每页大小等信息，供服务层与API层统一消费。

章节来源
- [BaseEntity.java](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java)
- [PageQuery.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)
- [PageResult.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)

## 架构总览
Domain层在DDD中承担“领域模型”的职责，强调以业务为中心建模，并通过基础类型抽象共性行为。分页相关类型作为通用基础设施，贯穿查询入口到数据访问层。

```mermaid
classDiagram
class BaseEntity {
+公共标识字段
+审计字段
+状态字段
+通用方法
}
class PageQuery {
+当前页
+每页大小
+排序规则
+过滤条件
+校验与规范化
}
class PageResult {
+数据列表
+总数
+当前页
+每页大小
+计算辅助方法
}
BaseEntity <|-- 领域实体 : "继承"
PageQuery --> 领域实体 : "作为查询输入"
PageResult --> 领域实体 : "作为查询输出"
```

图表来源
- [BaseEntity.java](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java)
- [PageQuery.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)
- [PageResult.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)

## 详细组件分析

### BaseEntity基础实体类
- 设计目标
  - 为所有领域实体提供统一的标识、审计与状态管理，减少重复代码。
  - 通过继承体系保证一致性，同时允许子类扩展业务特有字段与方法。
- 关键职责
  - 标识：提供唯一主键或业务键。
  - 审计：记录创建时间、更新时间、操作人等。
  - 状态：提供逻辑删除、启用/禁用等通用状态控制。
  - 通用方法：如equals/hashCode、toString、软删除标记等。
- 继承体系
  - 所有领域实体均继承该基类，从而获得一致的CRUD审计与状态管理能力。
- 复杂度与性能
  - 基类字段通常较小且稳定，对序列化与ORM映射开销影响有限。
  - 建议在equals/hashCode中谨慎使用大对象字段，避免性能问题。

章节来源
- [BaseEntity.java](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java)

### PageQuery分页查询参数
- 设计目标
  - 统一分页查询入参，屏蔽不同查询场景的分页细节差异。
  - 提供默认值与边界处理，确保查询稳定性。
- 关键职责
  - 页码与每页大小：支持默认值与上限限制。
  - 排序：支持多字段排序与方向控制。
  - 过滤：支持结构化过滤条件，便于动态拼装SQL。
  - 校验与规范化：对非法参数进行修正或拒绝。
- 复杂度与性能
  - 入参轻量，适合HTTP请求体或URL参数。
  - 建议将复杂过滤条件拆分为专用DTO，保持PageQuery简洁。

章节来源
- [PageQuery.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)

### PageResult分页结果封装
- 设计目标
  - 统一分页查询出参，向上层提供一致的分页数据结构。
  - 提供计算辅助方法，简化前端展示逻辑。
- 关键职责
  - 数据列表：承载当前页实体集合。
  - 总数：用于计算总页数。
  - 页码与每页大小：与入参保持一致性。
  - 计算辅助：如是否首页、末页、总页数等。
- 复杂度与性能
  - 出参轻量，适合JSON序列化返回。
  - 注意大数据量下避免在内存中构建超大集合。

章节来源
- [PageResult.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)

### 领域模型命名规范与字段定义标准
- 命名规范
  - 实体类采用名词单数形式，体现业务概念，如订单、用户、商品等。
  - 字段名遵循小驼峰，语义清晰，避免缩写歧义。
  - 枚举与常量集中管理，使用全大写加下划线风格。
- 字段定义标准
  - 标识字段：建议使用雪花ID或UUID，避免自增ID带来的分库分表问题。
  - 审计字段：创建时间、更新时间、创建人、更新人等由基类统一管理。
  - 状态字段：使用枚举表达业务状态，禁止魔法数字。
  - 敏感信息：密码、密钥等不直接持久化，采用脱敏或加密存储。
- 数据验证规则
  - 非空、长度、格式、范围等约束在领域层明确表达。
  - 使用注解或自定义校验器，结合统一异常处理机制。
  - 对外部输入进行白名单校验，防止注入与越权。

[本节为通用规范说明，不直接分析具体文件]

### DO对象与Mapper接口的映射关系
- DO对象定位
  - DO是面向数据库的数据对象，关注持久化结构与性能。
  - 与领域实体解耦，避免领域模型被持久化细节污染。
- 映射策略
  - 一对一映射：字段名一致时可直接映射；不一致时使用转换器或显式配置。
  - 一对多/多对一：通过外键与关联查询，必要时拆分多个DO以降低耦合。
  - 枚举与日期：使用类型转换器处理序列化与反序列化。
- Mapper接口
  - 面向领域服务的DAO接口，仅暴露必要的CRUD与查询方法。
  - 复杂查询通过XML或注解SQL实现，保持接口简洁。
- 转换层
  - 在Service层进行领域实体与DO之间的双向转换，保持分层清晰。

[本节为通用映射策略说明，不直接分析具体文件]

### 领域模型与数据库表的对应策略
- 表设计原则
  - 一张表对应一个DO，DO再映射到一个或多个领域实体。
  - 历史与快照：重要变更通过快照表或事件表记录。
  - 软删除：通过状态字段实现，避免物理删除导致的数据丢失。
- 索引与查询
  - 根据查询热点建立复合索引，避免全表扫描。
  - 分页查询使用覆盖索引提升性能。
- 版本与演进
  - 表结构变更需考虑向后兼容，新增字段带默认值。
  - 迁移脚本纳入版本管理，灰度发布与回滚策略完备。

[本节为通用策略说明，不直接分析具体文件]

### 新领域实体的创建指南
- 步骤概览
  - 在entity目录下创建领域实体类，继承BaseEntity。
  - 定义业务字段与领域行为，遵循命名与验证规范。
  - 在extra/DO下创建对应的DO对象，定义持久化字段。
  - 在mapper目录下创建Mapper接口，声明必要的数据访问方法。
  - 在Service层实现领域逻辑，完成实体与DO的转换。
- 注意事项
  - 保持领域实体无外部框架依赖，确保可测试性。
  - 分页查询使用PageQuery与PageResult，避免散落的分页参数。
  - 审计与状态由基类统一管理，不要在实体中重复实现。

[本节为通用创建指南，不直接分析具体文件]

### 数据访问模式
- 典型流程
  - 接收PageQuery入参，进行参数校验与规范化。
  - 调用Mapper执行分页查询，返回DO集合与总数。
  - 将DO转换为领域实体集合，封装为PageResult返回。
- 错误处理
  - 统一异常类型与错误码，区分业务异常与系统异常。
  - 对数据库异常进行捕获与降级，保障可用性。
- 事务边界
  - 写操作在Service层开启事务，保证一致性。
  - 读操作尽量只读事务或无事务，降低锁竞争。

[本节为通用数据访问模式说明，不直接分析具体文件]

## 依赖关系分析
- 内聚与耦合
  - BaseEntity、PageQuery、PageResult相互独立，低耦合高内聚。
  - 领域实体依赖BaseEntity，但不依赖持久化细节。
- 外部依赖
  - 分页类型可与任意ORM或查询框架集成，保持抽象。
- 潜在循环依赖
  - 领域层不应反向依赖持久化层，避免循环引用。

```mermaid
graph LR
Base["BaseEntity"] --> Entity["领域实体"]
PQ["PageQuery"] --> Service["服务层"]
PR["PageResult"] --> API["API层"]
Service --> Mapper["Mapper接口"]
Mapper --> DB["数据库"]
```

图表来源
- [BaseEntity.java](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java)
- [PageQuery.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)
- [PageResult.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)

章节来源
- [BaseEntity.java](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java)
- [PageQuery.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)
- [PageResult.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)

## 性能考量
- 分页优化
  - 合理设置每页大小上限，避免过大页面导致内存压力。
  - 使用覆盖索引与延迟关联，减少回表开销。
- 序列化与反序列化
  - 避免在领域实体中包含大对象或冗余字段。
  - 按需返回字段，减少网络传输体积。
- 缓存策略
  - 对热点查询结果进行缓存，注意失效与一致性。
  - 分页结果不建议长期缓存，避免数据陈旧。

[本节为通用性能指导，不直接分析具体文件]

## 故障排查指南
- 常见问题
  - 分页参数非法：检查页码与每页大小的边界处理。
  - 审计字段为空：确认基类初始化与拦截器生效。
  - 状态字段不一致：核对枚举定义与状态机流转。
- 日志与追踪
  - 关键路径添加日志，记录入参与出参。
  - 使用链路追踪定位慢查询与异常点。
- 单元测试
  - 对分页边界条件进行用例覆盖。
  - 对领域不变式与约束进行断言。

[本节为通用故障排查指导，不直接分析具体文件]

## 结论
Domain领域模型层通过BaseEntity、PageQuery与PageResult构建了稳定的基础能力，支撑领域实体的统一建模与分页查询的一致性体验。遵循命名规范、字段标准与验证规则，配合DO与Mapper的清晰映射策略，可有效提升系统的可维护性与可扩展性。新实体的创建应严格遵循分层与转换约定，确保领域纯净与数据访问高效。

## 附录
- 术语
  - 领域实体：表达业务概念与行为的对象。
  - DO对象：面向数据库的数据传输对象。
  - Mapper接口：数据访问抽象，屏蔽底层实现细节。
- 参考
  - 领域驱动设计实践：强调以业务为中心建模，保持领域模型纯净。
  - 分页最佳实践：统一入参与出参，提升复用性与一致性。