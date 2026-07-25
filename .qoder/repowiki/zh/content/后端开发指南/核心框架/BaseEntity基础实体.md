# BaseEntity基础实体

<cite>
**本文引用的文件**
- [BaseEntity.java](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java)
- [PageQuery.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)
- [PageResult.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)
- [application.yml](file://backend/api/src/main/resources/application.yml)
- [domain/pom.xml](file://backend/domain/pom.xml)
- [api/pom.xml](file://backend/api/pom.xml)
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
本文件围绕 BaseEntity 基础实体展开，系统阐述其设计模式、通用字段定义（如 id、createdAt、updatedAt）、继承机制与使用方式。结合当前仓库中的 MyBatis + Spring Boot 配置，说明如何在实际项目中以 BaseEntity 作为所有业务实体的基类，并给出数据库映射、审计字段自动填充等高级用法的实践建议。同时提供与 JPA/MyBatis 的集成要点与性能考量，帮助读者在保持代码一致性的同时提升可维护性与扩展性。

## 项目结构
- BaseEntity 位于 domain 模块的 common 包中，作为领域层的通用基础类型。
- PageQuery、PageResult 同属 common 包，用于分页查询与结果封装，常与基于 BaseEntity 的业务实体配合使用。
- 后端采用 Spring Boot + MyBatis，数据源与 MyBatis 行为通过 application.yml 配置；domain 模块引入 mybatis-spring-boot-starter 与 MySQL 驱动。

```mermaid
graph TB
subgraph "Domain层"
BE["BaseEntity"]
PQ["PageQuery"]
PR["PageResult<T>"]
end
subgraph "API层"
APP["ScaffoldApplication"]
end
subgraph "配置"
CFG["application.yml"]
POM_D["domain/pom.xml"]
POM_API["api/pom.xml"]
end
BE --> PQ
BE --> PR
APP --> CFG
APP --> POM_API
POM_D --> CFG
```

图表来源
- [BaseEntity.java:1-18](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java#L1-L18)
- [PageQuery.java:1-24](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java#L1-L24)
- [PageResult.java:1-29](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java#L1-L29)
- [application.yml:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)
- [domain/pom.xml:1-18](file://backend/domain/pom.xml#L1-L18)
- [api/pom.xml:1-29](file://backend/api/pom.xml#L1-L29)

章节来源
- [BaseEntity.java:1-18](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java#L1-L18)
- [PageQuery.java:1-24](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java#L1-L24)
- [PageResult.java:1-29](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java#L1-L29)
- [application.yml:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)
- [domain/pom.xml:1-18](file://backend/domain/pom.xml#L1-L18)
- [api/pom.xml:1-29](file://backend/api/pom.xml#L1-L29)

## 核心组件
- BaseEntity：抽象基类，统一提供 id、createdAt、updatedAt 三个通用字段及对应的 getter/setter，便于各业务实体复用。
- PageQuery：分页查询参数封装，包含页码、每页大小与偏移量计算。
- PageResult：分页结果封装，包含列表、总数、页码、每页大小与总页数计算。

这些组件共同构成领域层的基础设施，为后续业务实体与数据访问层提供一致的契约与能力。

章节来源
- [BaseEntity.java:1-18](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java#L1-L18)
- [PageQuery.java:1-24](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java#L1-L24)
- [PageResult.java:1-29](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java#L1-L29)

## 架构总览
下图展示 BaseEntity 在整体架构中的位置及其与分页组件的关系，以及 MyBatis 与 Spring Boot 的配置入口。

```mermaid
classDiagram
class BaseEntity {
+Long getId()
+void setId(Long id)
+Long getCreatedAt()
+void setCreatedAt(Long createdAt)
+Long getUpdatedAt()
+void setUpdatedAt(Long updatedAt)
}
class PageQuery {
+int getPageNo()
+void setPageNo(int pageNo)
+int getPageSize()
+void setPageSize(int pageSize)
+int getOffset()
}
class PageResult~T~ {
+T[] getList()
+void setList(T[] list)
+long getTotal()
+void setTotal(long total)
+int getPageNo()
+void setPageNo(int pageNo)
+int getPageSize()
+void setPageSize(int pageSize)
+int getTotalPages()
}
BaseEntity <.. PageQuery : "常被业务实体与分页查询共用"
BaseEntity <.. PageResult : "业务实体常作为泛型T"
```

图表来源
- [BaseEntity.java:1-18](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java#L1-L18)
- [PageQuery.java:1-24](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java#L1-L24)
- [PageResult.java:1-29](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java#L1-L29)

## 详细组件分析

### BaseEntity 设计与用法
- 设计模式：抽象基类模式。通过继承获得统一的标识与审计字段，减少重复代码，保证领域模型的一致性。
- 通用字段：
  - id：主键标识，类型为 Long。
  - createdAt：创建时间戳，类型为 Long（毫秒级）。
  - updatedAt：更新时间戳，类型为 Long（毫秒级）。
- 生命周期管理建议：
  - 插入时设置 createdAt 与 updatedAt 为当前时间戳。
  - 更新时仅更新 updatedAt 为当前时间戳。
  - 建议在持久化前拦截或借助框架能力自动填充，避免业务代码侵入。
- 注解与映射：
  - 当前 BaseEntity 未包含任何 ORM 注解，保持纯领域模型风格。
  - 若使用 MyBatis，可在具体实体上使用 @TableName、@TableId、@TableField 等注解进行映射；或在 XML/注解 SQL 中按约定处理审计字段。
  - 若未来迁移至 JPA，可通过 @MappedSuperclass 将 BaseEntity 作为映射基类，并使用 @PrePersist/@PreUpdate 实现审计字段自动填充。

```mermaid
flowchart TD
Start(["实体保存流程"]) --> CheckType{"操作类型?"}
CheckType --> |新增| SetCreate["设置 createdAt = now()<br/>设置 updatedAt = now()"]
CheckType --> |更新| UpdateOnly["设置 updatedAt = now()"]
SetCreate --> Persist["执行持久化"]
UpdateOnly --> Persist
Persist --> End(["完成"])
```

图表来源
- [BaseEntity.java:1-18](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java#L1-L18)

章节来源
- [BaseEntity.java:1-18](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java#L1-L18)

### 分页组件与 BaseEntity 的配合
- PageQuery 提供分页参数与偏移量计算，常用于构建查询条件。
- PageResult 封装返回的分页数据，泛型 T 通常是以 BaseEntity 为基类的业务实体。
- 典型流程：Controller/Service 接收 PageQuery -> 调用 Mapper/Repository -> 返回 PageResult<BaseEntity子类>。

```mermaid
sequenceDiagram
participant Client as "调用方"
participant Service as "服务层"
participant Mapper as "数据访问层"
participant DB as "数据库"
Client->>Service : 传入 PageQuery
Service->>Mapper : 查询(含分页参数)
Mapper->>DB : SELECT ... LIMIT offset, size
DB-->>Mapper : 记录集合
Mapper-->>Service : List<Entity extends BaseEntity>
Service->>Service : 组装 PageResult
Service-->>Client : PageResult<Entity>
```

图表来源
- [PageQuery.java:1-24](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java#L1-L24)
- [PageResult.java:1-29](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java#L1-L29)

章节来源
- [PageQuery.java:1-24](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java#L1-L24)
- [PageResult.java:1-29](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java#L1-L29)

### 数据库映射与审计字段自动填充（MyBatis）
- 当前应用使用 MyBatis + Spring Boot，application.yml 中启用下划线转驼峰映射。
- 推荐做法：
  - 在实体上标注表名与字段映射（如 @TableName、@TableId、@TableField），确保 id、created_at、updated_at 正确映射。
  - 使用 MyBatis 插件或拦截器在 insert/update 前自动填充 createdAt/updatedAt。
  - 或使用 XML/注解 SQL 在插入与更新语句中显式赋值。
- 注意事项：
  - 时间戳单位需与数据库字段类型一致（通常为毫秒或秒）。
  - 批量更新时需确保 updated_at 被正确刷新。

章节来源
- [application.yml:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)
- [BaseEntity.java:1-18](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java#L1-L18)

### 与 JPA 的集成方式（概念性指导）
- 将 BaseEntity 标记为 @MappedSuperclass，使所有继承它的实体共享映射。
- 使用 @PrePersist 设置 createdAt 与 updatedAt，使用 @PreUpdate 设置 updatedAt。
- 主键策略建议使用自增或雪花算法生成 Long 类型 id。
- 优点：无需在每个实体重复声明公共字段与逻辑，简化映射与生命周期管理。

[本节为概念性说明，不直接分析具体文件]

## 依赖分析
- domain 模块依赖 mybatis-spring-boot-starter 与 mysql-connector-java，表明领域层可直接参与 MyBatis 的数据映射。
- api 模块依赖 spring-boot-starter-web，作为应用启动与 HTTP 接口入口。

```mermaid
graph LR
API["scaffold-api"] --> WEB["spring-boot-starter-web"]
API --> BUS["scaffold-business"]
DOMAIN["scaffold-domain"] --> MYBATIS["mybatis-spring-boot-starter"]
DOMAIN --> MYSQL["mysql-connector-java"]
```

图表来源
- [api/pom.xml:1-29](file://backend/api/pom.xml#L1-L29)
- [domain/pom.xml:1-18](file://backend/domain/pom.xml#L1-L18)

章节来源
- [api/pom.xml:1-29](file://backend/api/pom.xml#L1-L29)
- [domain/pom.xml:1-18](file://backend/domain/pom.xml#L1-L18)

## 性能考虑
- 时间戳类型：使用 Long 存储毫秒时间戳，避免字符串转换开销，利于索引与排序。
- 分页查询：合理设置 pageSize，避免过大导致内存压力；利用 getOffset() 计算偏移量，配合 LIMIT/OFFSET 提升查询效率。
- 审计字段更新：仅在更新时修改 updatedAt，避免不必要的写入放大。
- 映射优化：开启下划线转驼峰可减少字段映射配置成本；必要时对常用查询字段建立索引。

[本节为通用性能建议，不直接分析具体文件]

## 故障排查指南
- 时间戳异常：
  - 检查插入/更新路径是否正确设置 createdAt/updatedAt。
  - 确认数据库字段类型与时间戳单位一致。
- 分页结果异常：
  - 校验 PageQuery 的 pageNo、pageSize 是否合法。
  - 检查 getOffset() 计算是否与数据库 LIMIT/OFFSET 语义匹配。
- 映射问题：
  - 确认实体字段与数据库列名映射关系（下划线与驼峰）。
  - 检查主键映射是否正确，避免 id 为空或重复。

章节来源
- [PageQuery.java:1-24](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java#L1-L24)
- [PageResult.java:1-29](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java#L1-L29)
- [application.yml:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)

## 结论
BaseEntity 通过抽象基类模式统一了领域实体的标识与审计字段，提升了代码复用性与一致性。结合 PageQuery 与 PageResult，形成完整的分页查询与结果封装体系。在当前 MyBatis + Spring Boot 的技术栈下，建议通过注解映射与拦截器实现审计字段的自动填充，并在未来如需迁移到 JPA 时，利用 @MappedSuperclass 与生命周期回调无缝演进。遵循本文的实践建议，可在保证性能与可维护性的同时，快速扩展各类业务实体。

[本节为总结性内容，不直接分析具体文件]

## 附录
- 示例：如何以 BaseEntity 为基础扩展自定义业务实体（概念步骤）
  - 新建实体类继承 BaseEntity。
  - 添加业务字段与对应 getter/setter。
  - 在实体上配置表名与字段映射（MyBatis）或注解（JPA）。
  - 在插入/更新路径中确保审计字段自动填充。
  - 使用 PageQuery 与 PageResult 进行分页查询与返回。

[本节为概念性指导，不直接分析具体文件]