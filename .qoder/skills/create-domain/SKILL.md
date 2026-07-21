---
name: create-domain
description: 生成 Domain 层代码：Entity + Mapper，用于新增数据实体。当需要为某个数据库表创建对应的 Entity 和 Mapper 时使用。
---

# create-domain

## 目的
生成 Domain 层代码：Entity（继承 BaseEntity）+ Mapper（MyBatis 注解 SQL）。

## 前置规范
**必须先读取并严格遵循** `.qoder/rules/java-domain-layer.mdc`

## 工作流
1. 确认实体名称和对应的数据库表
2. 确认字段列表（排除 id / createdAt / updatedAt / createBy / updateBy，这五个由 BaseEntity 提供）
3. 生成 Entity（继承 BaseEntity，以 Entity 结尾）
4. 生成 Mapper（MyBatis 注解方式）
5. 输出到 domain 模块

## 输出文件

| 文件 | 路径 |
|------|------|
| Entity | `backend/domain/src/main/java/com/harness/domain/entity/{Name}Entity.java` |
| Mapper | `backend/domain/src/main/java/com/harness/domain/mapper/{Name}Mapper.java` |

## 约束
- Entity 必须继承 `BaseEntity`，禁止重复定义 id / createdAt / updatedAt / createBy / updateBy
- Entity 类名必须以 `Entity` 结尾
- Mapper 使用 MyBatis 注解（`@Select` / `@Insert` / `@Update` / `@Delete`）
- Mapper 命名：`{Name}Mapper`（去掉 Entity 后缀）
- 必须包含版权注释
