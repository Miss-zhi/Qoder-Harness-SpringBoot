# MyBatis Mapper接口

<cite>
**本文引用的文件**   
- [ScaffoldApplication.java](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java)
- [application.yml](file://backend/api/src/main/resources/application.yml)
- [pom.xml（聚合根）](file://backend/pom.xml)
- [domain模块pom.xml](file://backend/domain/pom.xml)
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
本文件面向MyBatis Mapper接口的开发规范与最佳实践，结合当前脚手架工程的结构与配置，系统阐述：
- Mapper接口命名与方法定义约定
- SQL映射文件组织方式
- @Mapper注解与自动扫描配置
- CRUD实现模式与复杂查询封装
- 结果集映射配置（字段映射、关联查询、嵌套对象）
- 事务管理在数据访问层的应用
- 性能优化技巧（批量操作、缓存、连接池调优）

## 项目结构
后端采用多模块Maven工程，关键模块职责如下：
- api：应用入口、Web层、全局异常处理、Spring Boot启动类及MyBatis自动扫描配置
- domain：领域模型、通用分页/基础实体、以及未来存放Mapper接口与SQL映射文件的位置
- framework：通用框架能力（如统一返回体等）
- business：业务服务层（Service）
- test相关模块：集成测试与质量保障

```mermaid
graph TB
subgraph "API模块"
A["ScaffoldApplication.java<br/>启动类+@MapperScan"]
B["application.yml<br/>数据源与MyBatis配置"]
end
subgraph "Domain模块"
C["BaseEntity.java<br/>基础实体"]
D["PageQuery.java<br/>分页查询参数"]
E["PageResult.java<br/>分页结果"]
F["mapper/*<br/>待实现的Mapper接口与XML"]
end
subgraph "Framework模块"
G["Result.java<br/>统一返回体"]
end
subgraph "Business模块"
H["Service实现<br/>调用Mapper"]
end
A --> B
A --> F
H --> F
F --> C
F --> D
F --> E
H --> G
```

图表来源 
- [ScaffoldApplication.java:12-13](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java#L12-L13)
- [application.yml:6-15](file://backend/api/src/main/resources/application.yml#L6-L15)
- [BaseEntity.java:1-18](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java#L1-L18)
- [PageQuery.java:1-24](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java#L1-L24)
- [PageResult.java:1-29](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java#L1-L29)

章节来源
- [ScaffoldApplication.java:12-13](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java#L12-L13)
- [application.yml:6-15](file://backend/api/src/main/resources/application.yml#L6-L15)
- [pom.xml（聚合根）:30-66](file://backend/pom.xml#L30-L66)
- [domain模块pom.xml:13-17](file://backend/domain/pom.xml#L13-L17)

## 核心组件
- 启动类与自动扫描
  - 通过@SpringBootApplication启用自动装配
  - 使用@ComponentScan扫描api、business、domain包
  - 使用@MapperScan("com.scaffold.domain.mapper")扫描Mapper接口
- 数据源与MyBatis配置
  - 数据源URL、用户名、密码通过环境变量注入
  - 开启下划线转驼峰映射（map-underscore-to-camel-case=true），简化字段映射
- 领域通用组件
  - BaseEntity：提供id、createdAt、updatedAt等公共字段
  - PageQuery：分页查询入参，包含页码、页大小与偏移量计算
  - PageResult：分页结果封装，包含列表、总数、页码、页大小与总页数计算

章节来源
- [ScaffoldApplication.java:12-13](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java#L12-L13)
- [application.yml:6-15](file://backend/api/src/main/resources/application.yml#L6-L15)
- [BaseEntity.java:1-18](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java#L1-L18)
- [PageQuery.java:1-24](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java#L1-L24)
- [PageResult.java:1-29](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java#L1-L29)

## 架构总览
下图展示了从Controller到Mapper的数据访问链路，以及MyBatis自动扫描与配置的作用点。

```mermaid
sequenceDiagram
participant Client as "客户端"
participant Controller as "Controller"
participant Service as "Service"
participant Mapper as "Mapper接口"
participant MyBatis as "MyBatis运行时"
participant DB as "数据库"
Client->>Controller : "HTTP请求"
Controller->>Service : "调用业务方法"
Service->>Mapper : "执行CRUD或复杂查询"
Mapper->>MyBatis : "解析SQL并绑定参数"
MyBatis->>DB : "执行SQL"
DB-->>MyBatis : "返回结果集"
MyBatis-->>Mapper : "映射为Java对象"
Mapper-->>Service : "返回数据"
Service-->>Controller : "组装响应"
Controller-->>Client : "HTTP响应"
```

图表来源 
- [ScaffoldApplication.java:12-13](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java#L12-L13)
- [application.yml:6-15](file://backend/api/src/main/resources/application.yml#L6-L15)

## 详细组件分析

### 启动类与自动扫描配置
- 作用
  - 启用Spring Boot应用
  - 指定组件扫描范围，确保domain中的Mapper被识别
  - 通过@MapperScan注册所有Mapper接口代理
- 关键点
  - @MapperScan的包路径需与实际Mapper接口所在包一致
  - 若新增模块，需确认ComponentScan是否覆盖新包

章节来源
- [ScaffoldApplication.java:12-13](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java#L12-L13)

### 数据源与MyBatis配置
- 数据源
  - 通过环境变量注入DB_URL、DB_USERNAME、DB_PASSWORD
  - 驱动类名固定为MySQL驱动
- MyBatis
  - 开启下划线转驼峰，减少XML中字段映射配置
  - 可在此基础上扩展日志、类型别名、插件等

章节来源
- [application.yml:6-15](file://backend/api/src/main/resources/application.yml#L6-L15)

### 领域通用组件
- BaseEntity
  - 提供id、创建时间、更新时间等公共字段，便于统一审计
- PageQuery
  - 提供pageNo、pageSize与offset计算，简化分页SQL编写
- PageResult
  - 封装list、total、pageNo、pageSize与总页数计算，统一分页返回结构

章节来源
- [BaseEntity.java:1-18](file://backend/domain/src/main/java/com/scaffold/domain/common/BaseEntity.java#L1-L18)
- [PageQuery.java:1-24](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java#L1-L24)
- [PageResult.java:1-29](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java#L1-L29)

### Mapper接口设计规范与最佳实践
- 命名约定
  - 接口名以业务实体命名，后缀为Mapper，例如UserMapper、OrderMapper
  - 包路径遵循com.scaffold.domain.mapper.*按业务域划分
- 方法定义标准
  - 基础CRUD：insert、update、delete、selectById
  - 条件查询：selectByXxx、selectListByXxx
  - 分页查询：selectPage(PageQuery, 查询条件) -> List<T>；配合count查询
  - 批量操作：batchInsert、batchUpdate、batchDelete
  - 返回值建议：单条对象、集合、分页结果PageResult<T>、影响行数int
- SQL映射文件组织
  - XML文件与Mapper接口同名同包，或使用<mapper resource="..."/>集中声明
  - 将SQL按功能分组，使用<sql>片段复用公共片段
  - 动态SQL使用<if><foreach><where>等标签增强可读性与可维护性

章节来源
- [ScaffoldApplication.java:12-13](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java#L12-L13)
- [application.yml:13-15](file://backend/api/src/main/resources/application.yml#L13-L15)

### CRUD实现模式
- 基础增删改查
  - insert：插入单条记录，返回影响行数；如需主键回填，使用useGeneratedKeys与keyProperty
  - update：根据主键更新，支持选择性更新（动态SQL）
  - delete：根据主键删除，返回影响行数
  - selectById：根据主键查询单条记录
- 自定义复杂查询
  - 使用<where><if>构建动态条件
  - 使用<choose><when><otherwise>处理多分支条件
  - 使用<trim><set>避免多余逗号或关键字
  - 使用<bind>生成可复用表达式

章节来源
- [application.yml:13-15](file://backend/api/src/main/resources/application.yml#L13-L15)

### 结果集映射配置
- 字段映射
  - 开启map-underscore-to-camel-case后，数据库字段user_name自动映射到userName
  - 特殊场景可使用resultMap显式定义字段映射
- 关联查询
  - 一对一：使用<association>嵌套映射
  - 一对多：使用<collection>嵌套映射
- 嵌套对象处理
  - 合理拆分DTO/VO，避免过度耦合实体
  - 对复杂查询结果进行投影，仅返回必要字段

章节来源
- [application.yml:13-15](file://backend/api/src/main/resources/application.yml#L13-L15)

### 完整示例指引（从简单到复杂）
- 单表CRUD
  - 定义UserMapper接口与UserMapper.xml
  - 实现insert、update、delete、selectById、selectListByCondition
- 分页查询
  - 使用PageQuery作为入参，配合count与limit实现分页
  - 返回PageResult<User>封装结果
- 关联查询
  - 订单与订单项：使用<association>/<collection>组合映射
  - 用户与角色：多对多中间表映射

章节来源
- [PageQuery.java:1-24](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java#L1-L24)
- [PageResult.java:1-29](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java#L1-L29)

### 事务管理在数据访问层的应用
- 声明式事务
  - 在Service层方法上使用@Transactional，控制事务边界
  - 读多写少场景，可在Service层统一加事务，避免在Mapper层分散管理
- 编程式事务
  - 使用TransactionTemplate进行细粒度控制，适合复杂流程
- 注意事项
  - 避免在Mapper层直接管理事务
  - 长事务与锁竞争要谨慎评估，必要时拆分为多个短事务

章节来源
- [ScaffoldApplication.java:12-13](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java#L12-L13)

### 性能优化技巧
- 批量操作
  - 使用<foreach>批量插入/更新，减少往返次数
  - 大事务分批提交，避免一次性加载过多数据
- 缓存配置
  - 一级缓存（默认开启）：同一SqlSession内重复查询命中
  - 二级缓存：跨会话缓存，需谨慎开启并结合业务一致性要求
- 连接池调优
  - 调整最大连接数、空闲超时、最小空闲等参数
  - 监控慢SQL，使用EXPLAIN优化索引与查询计划
- 查询优化
  - 只取必要字段，避免SELECT *
  - 合理使用索引，避免函数包裹列导致索引失效

章节来源
- [application.yml:6-15](file://backend/api/src/main/resources/application.yml#L6-L15)

## 依赖关系分析
- Maven依赖
  - mybatis-spring-boot-starter：提供MyBatis与Spring Boot集成
  - mysql-connector-java：MySQL驱动
- 模块依赖
  - domain模块依赖framework与mybatis starter
  - api模块通过启动类扫描domain.mapper包

```mermaid
graph LR
API["api模块"] --> DOMAIN["domain模块"]
DOMAIN --> FRAMEWORK["framework模块"]
DOMAIN --> MYBATIS["mybatis-spring-boot-starter"]
DOMAIN --> MYSQL["mysql-connector-java"]
```

图表来源 
- [pom.xml（聚合根）:57-65](file://backend/pom.xml#L57-L65)
- [domain模块pom.xml:13-17](file://backend/domain/pom.xml#L13-L17)

章节来源
- [pom.xml（聚合根）:57-65](file://backend/pom.xml#L57-L65)
- [domain模块pom.xml:13-17](file://backend/domain/pom.xml#L13-L17)

## 性能考虑
- 批量写入优先于循环单条写入
- 分页查询务必带排序与限制，避免全表扫描
- 合理使用索引，关注执行计划与回表成本
- 控制事务粒度，避免长事务持有锁
- 开启必要的日志级别用于定位慢查询

[本节为通用指导，不直接分析具体文件]

## 故障排查指南
- 常见问题
  - Mapper未扫描：检查@MapperScan包路径是否正确
  - 字段映射失败：确认下划线转驼峰已开启或显式配置resultMap
  - 数据源连接失败：检查环境变量DB_URL、DB_USERNAME、DB_PASSWORD
  - 事务未生效：确认方法在@Transactional范围内且未被同类自调用绕过
- 排查步骤
  - 查看启动日志，确认Mapper接口是否被注册
  - 开启MyBatis SQL日志，观察实际执行的SQL与参数
  - 使用数据库工具验证SQL执行计划与索引命中情况

章节来源
- [ScaffoldApplication.java:12-13](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java#L12-L13)
- [application.yml:6-15](file://backend/api/src/main/resources/application.yml#L6-L15)

## 结论
本脚手架已具备MyBatis Mapper的基础运行环境：启动类完成自动扫描，配置文件启用下划线转驼峰映射，领域层提供通用分页与基础实体。后续只需在domain.mapper包下按规范定义Mapper接口与XML，即可快速实现CRUD与复杂查询。建议在Service层统一管理事务，结合批量操作、缓存与连接池调优提升整体性能。

[本节为总结性内容，不直接分析具体文件]

## 附录
- 推荐目录结构
  - com.scaffold.domain.entity：实体类
  - com.scaffold.domain.mapper：Mapper接口与XML映射文件
  - com.scaffold.domain.common：通用组件（BaseEntity、PageQuery、PageResult）
- 常用注解与配置
  - @Mapper：单个Mapper类标注（可选，因已使用@MapperScan）
  - @Select/@Insert/@Update/@Delete：注解式SQL（适用于简单SQL）
  - resultMap：复杂字段映射与关联映射
- 参考路径
  - 启动类与扫描：[ScaffoldApplication.java:12-13](file://backend/api/src/main/java/com/scaffold/api/ScaffoldApplication.java#L12-L13)
  - MyBatis配置：[application.yml:13-15](file://backend/api/src/main/resources/application.yml#L13-L15)
  - 分页组件：[PageQuery.java:1-24](file://backend/domain/src/main/java/com/scaffold/domain/common/PageQuery.java#L1-L24)、[PageResult.java:1-29](file://backend/domain/src/main/java/com/scaffold/domain/common/PageResult.java#L1-L29)