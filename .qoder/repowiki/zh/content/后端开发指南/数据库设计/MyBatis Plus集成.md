# MyBatis Plus集成

<cite>
**本文引用的文件**   
- [application.yml](file://backend/api/src/main/resources/application.yml)
- [ScaffoldApplication.java](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java)
- [BaseEntity.java](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java)
- [PageQuery.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)
- [PageResult.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)
- [pom.xml](file://backend/pom.xml)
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
本文件面向在本仓库中集成与使用 MyBatis Plus 的开发者，提供从配置、接口规范、CRUD 封装、分页查询、XML 映射与动态 SQL、条件构造器、插件与拦截器、性能监控到复杂查询优化、批量操作、事务管理、方言适配、连接池配置与 SQL 日志调试的系统化指导。文档既给出概念性说明，也结合当前仓库中的实际文件进行落地指引。

## 项目结构
后端采用多模块分层组织：api（对外接口）、domain（领域模型与通用基础）、framework（框架通用能力）、business（业务实现）。MyBatis Plus 的集成点主要分布在以下位置：
- 应用启动类：负责扫描 Mapper 包路径与初始化 Spring 上下文
- 数据源与 MyBatis Plus 相关配置：通过 application.yml 集中管理
- 领域实体与分页通用模型：位于 domain 模块，便于在 Service/Controller 层复用
- 依赖声明：位于各模块 pom.xml，引入 MyBatis Plus 及其扩展依赖

```mermaid
graph TB
subgraph "API 层"
API["ScaffoldApplication.java"]
YML["application.yml"]
end
subgraph "领域层"
BE["BaseEntity.java"]
PQ["PageQuery.java"]
PR["PageResult.java"]
end
subgraph "构建与依赖"
POM["pom.xml"]
end
API --> YML
API --> POM
API --> BE
API --> PQ
API --> PR
```

图表来源
- [ScaffoldApplication.java](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java)
- [application.yml](file://backend/api/src/main/resources/application.yml)
- [BaseEntity.java](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java)
- [PageQuery.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)
- [PageResult.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)
- [pom.xml](file://backend/pom.xml)

章节来源
- [ScaffoldApplication.java](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java)
- [application.yml](file://backend/api/src/main/resources/application.yml)
- [BaseEntity.java](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java)
- [PageQuery.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)
- [PageResult.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)
- [pom.xml](file://backend/pom.xml)

## 核心组件
- 启动与扫描
  - 在应用启动类上启用自动配置与 Mapper 扫描，确保 MyBatis Plus 能发现并注册所有 Mapper 接口
  - 建议将 Mapper 接口统一放置在独立包下，并通过注解指定扫描范围
- 数据源与全局配置
  - 在 application.yml 中配置数据库连接信息、驱动、连接池参数以及 MyBatis Plus 的全局策略（如逻辑删除、主键策略、驼峰命名等）
- 领域模型与分页
  - BaseEntity 作为实体基类，可约定公共字段（如创建时间、更新时间、逻辑删除标记等）
  - PageQuery 与 PageResult 用于承载分页请求与响应，配合 MyBatis Plus 的分页插件完成分页查询

章节来源
- [ScaffoldApplication.java](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java)
- [application.yml](file://backend/api/src/main/resources/application.yml)
- [BaseEntity.java](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java)
- [PageQuery.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)
- [PageResult.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)

## 架构总览
下图展示了典型的数据访问流程：Controller 调用 Service，Service 通过 Mapper 接口发起 CRUD 或分页查询，底层由 MyBatis Plus 生成 SQL 并执行，最终返回结果给上层。

```mermaid
sequenceDiagram
participant C as "控制器"
participant S as "服务层"
participant M as "Mapper接口"
participant MP as "MyBatis Plus"
participant DB as "数据库"
C->>S : "调用业务方法"
S->>M : "调用CRUD/分页方法"
M->>MP : "解析方法与注解/XML"
MP->>DB : "执行SQL"
DB-->>MP : "返回结果集"
MP-->>M : "封装为实体/分页对象"
M-->>S : "返回结果"
S-->>C : "返回业务结果"
```

图表来源
- [ScaffoldApplication.java](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java)
- [application.yml](file://backend/api/src/main/resources/application.yml)

## 详细组件分析

### 启动与扫描配置
- 在应用启动类上启用自动配置与 Mapper 扫描，确保 MyBatis Plus 能够正确发现 Mapper 接口
- 建议将 Mapper 接口放在独立的包路径下，避免扫描到无关类导致启动失败

章节来源
- [ScaffoldApplication.java](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java)

### 数据源与全局配置
- 在 application.yml 中配置数据源、连接池与 MyBatis Plus 全局策略
- 常见配置项包括：
  - 数据源 URL、用户名、密码、驱动类名
  - 连接池大小、超时、空闲回收等
  - MyBatis Plus 全局策略：主键策略、逻辑删除字段、驼峰转下划线、是否打印 SQL 等

章节来源
- [application.yml](file://backend/api/src/main/resources/application.yml)

### 领域模型与分页模型
- BaseEntity
  - 作为实体基类，建议包含公共审计字段（如创建时间、更新时间）与逻辑删除标记
  - 通过注解或继承方式与 MyBatis Plus 的元数据处理器协作，减少样板代码
- PageQuery 与 PageResult
  - PageQuery 用于封装分页请求参数（页码、每页条数、排序字段等）
  - PageResult 用于封装分页结果（数据列表、总数、页码信息等），便于与前端交互

章节来源
- [BaseEntity.java](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java)
- [PageQuery.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)
- [PageResult.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)

### Mapper 接口定义规范
- 继承 MyBatis Plus 提供的 BaseMapper<T>，即可获得常用 CRUD 方法
- 自定义方法可通过注解或 XML 编写；复杂查询建议使用 XML 提升可读性与维护性
- 建议在接口上使用 @Mapper 注解或在启动类中指定扫描包路径

章节来源
- [ScaffoldApplication.java](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java)

### CRUD 操作封装
- 单表增删改查可直接使用 BaseMapper 提供的方法
- 批量插入可使用 IService 或自定义批量方法，注意控制批次大小以避免内存溢出
- 更新时建议按主键精确更新，或使用条件构造器限定范围

章节来源
- [ScaffoldApplication.java](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java)

### 分页查询实现
- 使用 MyBatis Plus 的分页插件与 IPage/Page 对象进行分页
- 在 Service 层根据 PageQuery 构造分页参数，调用 Mapper 的分页方法，返回 PageResult 给 Controller
- 建议在 application.yml 中开启分页插件并配置默认分页参数

章节来源
- [application.yml](file://backend/api/src/main/resources/application.yml)
- [PageQuery.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)
- [PageResult.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)

### XML 映射文件编写
- 对于复杂查询、多表关联、聚合统计等场景，推荐使用 XML 映射文件
- 在 application.yml 中配置 mapper-locations，使 MyBatis Plus 能加载对应 XML
- 在 XML 中使用 <select>/<insert>/<update>/<delete> 标签定义 SQL，并结合 <where>/<if>/<foreach> 等动态 SQL 标签

章节来源
- [application.yml](file://backend/api/src/main/resources/application.yml)

### 动态 SQL 生成
- 使用 MyBatis 的动态 SQL 标签组合条件，避免拼接字符串带来的安全隐患与维护成本
- 常见用法：
  - <if> 判断非空条件
  - <where> 自动处理 AND/OR 前缀
  - <foreach> 批量 IN 条件
  - <choose>/<when>/<otherwise> 分支选择

章节来源
- [application.yml](file://backend/api/src/main/resources/application.yml)

### 条件构造器使用
- 使用 QueryWrapper/LambdaQueryWrapper 构建查询条件，支持链式调用
- 适用于简单过滤、排序、投影等场景；复杂条件仍推荐 XML
- 注意避免过度构造导致 SQL 过长或索引失效

章节来源
- [ScaffoldApplication.java](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java)

### 插件配置与拦截器开发
- 分页插件：在启动类或配置类中注册分页插件，使其生效
- 性能分析插件：在开发环境开启，输出 SQL 执行时间与耗时警告
- 自定义拦截器：实现 MyBatis 的 Interceptor 接口，可在 SQL 执行前后进行增强（如租户隔离、审计日志）

章节来源
- [ScaffoldApplication.java](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java)

### 性能监控设置
- 开启 SQL 日志：在 application.yml 中配置日志级别与格式化输出
- 使用性能分析插件：在开发/测试环境启用，生产环境关闭
- 关注慢 SQL：结合数据库慢查询日志与 MyBatis 日志定位瓶颈

章节来源
- [application.yml](file://backend/api/src/main/resources/application.yml)

### 复杂查询优化
- 合理使用索引：确保 WHERE、JOIN、ORDER BY 字段有合适索引
- 避免 SELECT *：仅查询必要字段，降低网络与序列化开销
- 拆分大查询：将复杂查询拆分为多次简单查询，在应用层组装
- 分页优化：深分页时使用延迟关联或覆盖索引

章节来源
- [application.yml](file://backend/api/src/main/resources/application.yml)

### 批量操作最佳实践
- 分批提交：将大批量写入拆分为多个小批次，降低事务锁竞争与内存占用
- 使用 JDBC batch：在 Mapper 中调用 JDBC 批处理方法，提高吞吐
- 幂等设计：对重复提交具备容错能力

章节来源
- [ScaffoldApplication.java](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java)

### 事务管理最佳实践
- 在 Service 层使用 @Transactional 标注事务边界
- 合理划分事务粒度，避免长事务影响并发
- 注意传播行为与回滚规则，必要时捕获异常并记录日志

章节来源
- [ScaffoldApplication.java](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java)

### 数据库方言适配
- 不同数据库的方言差异（分页语法、函数、类型）通过 MyBatis Plus 的方言配置适配
- 在 application.yml 中指定数据库类型，确保分页与元数据解析正确

章节来源
- [application.yml](file://backend/api/src/main/resources/application.yml)

### 连接池配置
- 选择合适的连接池（HikariCP、Druid 等），并在 application.yml 中配置关键参数
- 关键参数包括：最大连接数、最小空闲、连接超时、心跳检测等
- 监控连接池状态，防止连接泄漏与耗尽

章节来源
- [application.yml](file://backend/api/src/main/resources/application.yml)

### SQL 日志调试技巧
- 在 application.yml 中调整日志级别至 DEBUG，输出完整 SQL 与参数
- 使用格式化输出与彩色日志，提升可读性
- 结合数据库 EXPLAIN 分析执行计划，定位性能问题

章节来源
- [application.yml](file://backend/api/src/main/resources/application.yml)

## 依赖分析
MyBatis Plus 及其扩展依赖应在相应模块的 pom.xml 中声明。建议：
- 在父模块或公共模块中统一管理版本
- 按需引入分页、性能分析、代码生成等扩展依赖
- 避免引入不必要的依赖，减小包体积

章节来源
- [pom.xml](file://backend/pom.xml)

## 性能考虑
- 合理设置连接池参数，匹配业务峰值与数据库容量
- 开启 SQL 日志仅在开发/测试环境，生产环境谨慎开启
- 使用分页与只读副本分担压力
- 对热点数据进行缓存，减少数据库访问频率

[本节为通用性能建议，不直接分析具体文件]

## 故障排查指南
- 启动失败
  - 检查 Mapper 扫描路径是否正确
  - 确认 application.yml 中数据源配置无误
- 分页无效
  - 确认分页插件已注册
  - 检查数据库方言配置是否与目标数据库一致
- SQL 未输出
  - 检查日志级别与 MyBatis 日志配置
- 事务不回滚
  - 确认 @Transactional 标注位置与方法可见性
  - 检查异常类型是否在回滚范围内

章节来源
- [ScaffoldApplication.java](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java)
- [application.yml](file://backend/api/src/main/resources/application.yml)

## 结论
通过在启动类中正确配置扫描与插件、在 application.yml 中完善数据源与全局策略、在 domain 层抽象通用实体与分页模型，可以在本仓库中高效集成 MyBatis Plus。结合 XML 与条件构造器、分页插件、性能分析与日志调试，能够满足从简单 CRUD 到复杂查询的多场景需求。在生产环境中，应重点关注连接池、事务与慢 SQL 治理，持续优化系统稳定性与性能。

## 附录
- 参考路径
  - 启动与扫描：[ScaffoldApplication.java](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java)
  - 全局配置：[application.yml](file://backend/api/src/main/resources/application.yml)
  - 领域模型：[BaseEntity.java](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java)、[PageQuery.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java)、[PageResult.java](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java)
  - 依赖管理：[pom.xml](file://backend/pom.xml)