# MyBatis Mapper开发

<cite>
**本文引用的文件**   
- [pom.xml](file://backend/pom.xml)
- [application.yml](file://backend/api/src/main/resources/application.yml)
- [domain/pom.xml](file://backend/domain/pom.xml)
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
10. [附录](#附录)

## 简介
本指南面向使用 Spring Boot + MyBatis 的 Java 后端开发者，系统讲解 MyBatis Mapper 的开发规范与最佳实践。内容覆盖：
- Mapper 接口设计与注解配置（如 @Mapper、@Select/@Insert/@Update/@Delete、@Results/@ResultMap）
- SQL 映射文件的结构与动态 SQL（if/where/foreach/set/trim 等）
- 参数传递与结果集映射
- 复杂查询场景示例（多表关联、条件拼接、批量操作、分页查询）
- 性能优化、缓存配置、事务管理

本项目已引入 mybatis-spring-boot-starter 并启用驼峰命名自动映射，为后续 Mapper 开发提供了基础环境。

## 项目结构
后端采用多模块聚合工程，MyBatis 相关依赖在根 POM 中统一管理，Domain 模块引入 mybatis-spring-boot-starter 与 MySQL 驱动；API 模块提供应用启动与数据源配置。

```mermaid
graph TB
subgraph "后端聚合工程"
ROOT["根POM<br/>统一版本与依赖"] --> API["api 模块<br/>应用入口与配置"]
ROOT --> DOMAIN["domain 模块<br/>领域模型与通用类"]
ROOT --> FRAMEWORK["framework 模块<br/>框架工具"]
ROOT --> BUSINESS["business 模块<br/>业务实现"]
end
subgraph "运行时"
APP["Spring Boot 应用"] --> DS["数据源"]
APP --> MB["MyBatis 自动装配"]
MB --> MAPPER["Mapper 接口扫描"]
MB --> XML["XML 映射文件"]
DS --> DB["MySQL 数据库"]
end
API --> APP
DOMAIN --> MB
```

图表来源
- [pom.xml:1-130](file://backend/pom.xml#L1-L130)
- [application.yml:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)

章节来源
- [pom.xml:1-130](file://backend/pom.xml#L1-L130)
- [application.yml:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)

## 核心组件
- 数据源与 MyBatis 配置
  - 数据源通过环境变量注入 URL、用户名、密码，驱动为 MySQL Connector/J
  - MyBatis 开启下划线到驼峰的自动映射，简化字段映射
- 领域通用类
  - BaseEntity：实体基类，包含 id、createdAt、updatedAt
  - PageQuery/PageResult：分页查询入参与出参封装

章节来源
- [application.yml:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)
- [BaseEntity.java:1-18](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java#L1-L18)
- [PageQuery.java:1-24](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java#L1-L24)
- [PageResult.java:1-29](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java#L1-L29)

## 架构总览
下图展示从 Controller 到数据库的调用链路，以及 MyBatis 在其中的作用。

```mermaid
sequenceDiagram
participant C as "Controller"
participant S as "Service"
participant M as "Mapper 接口"
participant X as "XML 映射文件"
participant D as "数据源/连接池"
participant DB as "MySQL"
C->>S : 调用业务方法
S->>M : 调用 Mapper 方法
M->>X : 解析对应 SQL 语句
X->>D : 获取连接并执行 SQL
D-->>X : 返回结果集
X-->>M : 映射为对象/集合
M-->>S : 返回结果
S-->>C : 返回业务响应
```

图表来源
- [application.yml:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)
- [pom.xml:1-130](file://backend/pom.xml#L1-L130)

## 详细组件分析

### 1) Mapper 接口设计模式与注解
- 接口定义
  - 每个实体或视图建议一个 Mapper 接口，方法名体现操作语义（selectById、insert、update、deleteById 等）
  - 单条记录返回实体类型；多条记录返回 List<T>；无返回值用于写操作
- 常用注解
  - @Mapper：标记接口由 MyBatis 扫描生成代理
  - @Select/@Insert/@Update/@Delete：内联 SQL，适合简单语句
  - @Results/@Result：自定义列名与属性映射
  - @Param：多参数时命名参数
- 参数传递
  - 单个参数可直接使用；多个参数建议使用 @Param 或包装为 DTO/VO
  - 复杂条件可传入 Map 或专用 Query 对象（如 PageQuery）

章节来源
- [application.yml:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)
- [PageQuery.java:1-24](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java#L1-L24)

### 2) SQL 映射文件编写规范（XML）
- 文件组织
  - 推荐按模块/实体划分 namespace，与 Mapper 接口包路径一致
  - resultMap 集中管理复杂映射，避免重复配置
- 动态 SQL 常用标签
  - <if>：条件拼接
  - <where>：智能处理 AND/OR 前缀
  - <foreach>：批量 IN、批量插入
  - <set>：更新时动态设置字段
  - <trim>：灵活去除前后缀
- 结果集映射
  - 简单映射可使用自动驼峰映射
  - 复杂映射使用 resultMap 与 <association>/<collection> 做多表关联映射

章节来源
- [application.yml:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)

### 3) 复杂查询场景示例

#### 多表关联查询
- 使用 resultMap 组合主从表字段
- 使用 <association> 映射一对一，<collection> 映射一对多
- 注意 N+1 问题，优先使用 JOIN 一次性拉取

章节来源
- [application.yml:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)

#### 条件动态拼接
- 使用 <if> + <where> 构建可选查询条件
- 对字符串模糊匹配使用 CONCAT 或 LIKE 占位符
- 对日期范围使用 between 与时间戳转换

章节来源
- [application.yml:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)

#### 批量操作
- 批量插入：使用 <foreach> 构造 INSERT INTO ... VALUES (...)
- 批量更新：使用 <foreach> 构造 CASE WHEN 或 UPDATE ... WHERE id IN (...)
- 批量删除：IN 列表方式

章节来源
- [application.yml:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)

#### 分页查询
- 使用 PageQuery 传入 pageNo/pageSize，计算 offset
- 使用 LIMIT #{offset}, #{pageSize} 进行分页
- 返回 PageResult<T> 封装 list、total、pageNo、pageSize

```mermaid
flowchart TD
Start(["开始"]) --> BuildQuery["组装查询条件<br/>PageQuery + 可选条件"]
BuildQuery --> CountSQL["执行 COUNT 查询获取总数"]
CountSQL --> LimitSQL["执行 LIMIT 分页查询"]
LimitSQL --> MapResult["映射为 PageResult<T>"]
MapResult --> End(["结束"])
```

图表来源
- [PageQuery.java:1-24](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java#L1-L24)
- [PageResult.java:1-29](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java#L1-L29)

章节来源
- [PageQuery.java:1-24](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java#L1-L24)
- [PageResult.java:1-29](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java#L1-L29)

### 4) 结果集映射与实体基类
- 使用 BaseEntity 作为实体基类，统一 id、创建时间、更新时间字段
- 结合 MyBatis 的 map-underscore-to-camel-case=true，自动将下划线字段映射到驼峰属性
- 复杂嵌套对象使用 resultMap 与 association/collection

章节来源
- [BaseEntity.java:1-18](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java#L1-L18)
- [application.yml:1-15](file://backend/api/src/main/resources/application.yml#L1-L15)

## 依赖关系分析
- 根 POM 统一管理 MyBatis 与 MySQL 驱动版本
- Domain 模块依赖 mybatis-spring-boot-starter 与 mysql-connector-java
- API 模块负责应用启动与数据源配置

```mermaid
graph LR
RootPOM["根POM<br/>dependencyManagement"] --> MyBatisStarter["mybatis-spring-boot-starter"]
RootPOM --> MySQLDriver["mysql-connector-java"]
DomainPOM["domain/pom.xml"] --> MyBatisStarter
DomainPOM --> MySQLDriver
APIApp["api 应用"] --> DataSource["数据源配置"]
DataSource --> MySQLDriver
```

图表来源
- [pom.xml:1-130](file://backend/pom.xml#L1-L130)
- [domain/pom.xml:1-18](file://backend/domain/pom.xml#L1-L18)

章节来源
- [pom.xml:1-130](file://backend/pom.xml#L1-L130)
- [domain/pom.xml:1-18](file://backend/domain/pom.xml#L1-L18)

## 性能考虑
- SQL 层面
  - 避免 SELECT *，仅选择必要字段
  - 合理使用索引，避免函数包裹列导致索引失效
  - 控制 JOIN 数量与子查询复杂度
- MyBatis 层面
  - 开启二级缓存需谨慎，确保数据一致性要求
  - 合理设置 fetchSize 与 useCursor 处理大结果集
  - 批量操作使用 JDBC batch 提升写入性能
- 连接池与事务
  - 调整 HikariCP 连接池大小与超时
  - 明确事务边界，避免长事务与跨服务调用

[本节为通用指导，不直接分析具体文件]

## 故障排查指南
- 常见错误
  - 找不到 Mapper：检查 @Mapper 注解与包扫描路径
  - 字段映射异常：核对字段命名与 resultMap 配置
  - 动态 SQL 语法错误：打印最终 SQL 或使用日志调试
  - 分页结果不正确：确认 offset 计算与 LIMIT 顺序
- 定位手段
  - 开启 MyBatis SQL 日志（log-level 设置为 DEBUG）
  - 使用 EXPLAIN 分析慢查询
  - 检查数据源连接与权限

[本节为通用指导，不直接分析具体文件]

## 结论
本项目已具备 MyBatis 的基础运行环境与通用领域模型。基于本指南，可在 domain 模块中快速落地 Mapper 接口与 XML 映射文件，遵循动态 SQL 与结果集映射规范，并结合分页、批量、关联查询等场景完成复杂业务需求。配合性能优化与事务管理策略，可获得稳定高效的持久化层。

[本节为总结性内容，不直接分析具体文件]

## 附录
- 推荐目录结构
  - mapper：存放 Mapper 接口
  - resources/mapper：存放 XML 映射文件，namespace 与接口包路径一致
- 常用约定
  - 方法命名与 SQL 意图一致
  - 复杂映射集中在 resultMap
  - 分页统一使用 PageQuery/PageResult

[本节为补充信息，不直接分析具体文件]