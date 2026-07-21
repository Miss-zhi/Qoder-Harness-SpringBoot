---
name: create-service-it-test
description: Generates Service-layer integration tests (IT) for the business-test module, following the three-layer test directory convention with setup.sql/verify.sql data management. Covers CRUD methods with happy-path, error-path, and edge-case scenarios.
---

# create-service-it-test

## 目的

根据 Service 类的方法签名，自动生成 Service 层集成测试用例，输出到 `business-test` 模块，继承 `AbstractBusinessIT`。

## 前置规范

必须先读取以下文件：
- `.qoder/rules/java-service-test-layer.mdc` — setup.sql / verify.sql 规范、数据隔离规则
- `.qoder/rules/it-test-common.mdc` — 通用合规校验规则（目录结构、SQL 格式等）
- `.qoder/rules/it-service-test-validate.mdc` — Service IT 专属校验规则

## 工作流

```
接收指令（Service + 可选方法名）
    ↓
步骤 1：读取目标 Service 类，解析方法签名
    ↓
步骤 2：推断 Entity 和依赖关系
    ↓
步骤 3：生成方法→场景映射
    ↓
步骤 4：生成 setup.sql / verify.sql
    ↓
步骤 5：生成 IT 测试类（全量覆盖）
    ↓
步骤 6：读取 rule 逐项校验 → 不通过则修复 → 重校验
    ↓
步骤 7：mvn test-compile 验证编译
```

**指定单个方法的分支逻辑：**

| 用户指令 | 行为 |
|---------|------|
| "为 XxxService 生成测试" | 生成所有 public 方法的测试 |
| "为 XxxService 的 create 方法生成测试" | 仅生成 create 方法对应的场景 |
| "为 XxxService 生成测试，排除 delete" | 生成除 delete 外所有方法 |

当用户指定单个方法时：
1. IT 类仍**全量生成**（含该方法 + 其他已分析方法的测试）
2. SQL 目录仅生成该方法的 `setup.sql` / `verify.sql`
3. 若 IT 类已存在，按全量模式重写（包含所有已分析方法）

## 步骤 1：解析 Service 类

Service 类在 `com.harness.business.service` 或 `com.harness.component.*.implementations` 包下。

读取文件后，对每个 **public 方法** 分析：

| 信息 | 获取方式 |
|------|---------|
| 方法名 | 直接读取 |
| 参数列表 | 直接读取 |
| 返回类型 | 直接读取 |
| 抛出的异常 | `throws` / `throw new IllegalArgumentException` |

## 步骤 2：推断 Entity 与依赖关系

### Entity → 表名映射（命名约定）

表名 = 去掉 Entity 后缀 → 大驼峰转小写下划线：

| Entity | 表名 |
|--------|------|
| `RoleEntity` | `role` |
| `UserEntity` | `user` |
| `MemoryItemEntity` | `memory_item` |
| `MemorySessionEntity` | `memory_session` |
| `MemoryMessageEntity` | `memory_message` |
| `SkillEntity` | `skill` |

### 外键依赖链（清理顺序 1→5）

```
memory_message (1) → memory_session (2) → memory_item (3) → user (4) → role (5)
```

DELETE 顺序：从 1 到 5；INSERT 顺序：从 5 到 1

### 推断关联表

读取目标类的 import 语句，找到 `com.harness.domain.entity.*` 的引用，推断需要哪些上游表：

| Entity | 需要上游表 | 原因 |
|--------|-----------|------|
| `RoleEntity` | 无 | 独立表 |
| `UserEntity` | `role` | `role_id` 字段 |
| `MemoryItemEntity` | 无 | 独立表 |
| `MemorySessionEntity` | `user` + `role` | `user_id` 字段 |
| `MemoryMessageEntity` | `memory_session` | `session_id` 字段 |
| `SkillEntity` | 无 | 独立表 |

### 服务名 → kebab-case 转换（供 runSetup/runVerify 路径使用）

`{name}` 在路径 `service/{name}/{method}_{scenario}` 中必须为 kebab-case（小写中划线），转换规则：

| Service 类名 | 转换后 |
|-------------|--------|
| `RoleService` | `role-service` |
| `MemorySessionService` | `memory-session` |
| `UserService` | `user-service` |
| `SkillService` | `skill-service` |

规则：去掉 `Service` 后缀 → 大驼峰转小写中划线（每个大写字母前插入 `-` 后转小写）。

### 关键字段推断

读取 Entity 类中的字段声明，排除 BaseEntity 字段（`id`, `createdAt`, `updatedAt`, `createBy`, `updateBy`），仅填充关键业务字段。

### 时间戳与审计字段

所有 setup.sql 统一使用固定值：
```
create_by = 'test', update_by = 'test', created_at = 1720000000000, updated_at = 1720000000000
```

## 步骤 3：生成方法→场景映射

### 标准 CRUD 方法

| 方法模式 | 场景 | 需要 setup | 需要 verify | 说明 |
|---------|------|:----------:|:----------:|------|
| `listAll()` / `findAll()` | `listAll_withData` | ✅ | ✅ | 准备 2 条数据，验证返回数量和关键字段 |
| `listAll()` / `findAll()` | `listAll_noData` | ❌ | ❌ | 不准备数据，验证空列表 |
| `getById(Long)` / `findById(Long)` | `getById_existing` | ✅ | ✅ | 准备 1 条数据，验证关键字段 |
| `getById(Long)` / `findById(Long)` | `getById_nonExisting` | ❌ | ❌ | 用 99999 ID，验证 null 返回 |
| `create(...)` | `create_valid` | ✅（仅清理） | ✅ | 调用 create，验证写入的关键字段 |
| `update(Long, ...)` | `update_existing` | ✅ | ✅ | 准备数据，调用 update，验证字段变更 |
| `update(Long, ...)` | `update_nonExisting` | ❌ | ❌ | 用 99999 ID，验证 `IllegalArgumentException` |
| `delete(Long)` / `deleteById(Long)` | `delete_existing` | ✅ | ✅ | 准备数据，调用 delete，验证已删除 |

### 自定义业务方法

| 方法模式 | 场景 | 说明 |
|---------|------|------|
| `closeSession(Long)` | `closeSession_active` | 准备 ACTIVE 状态数据，验证变为 CLOSED |
| `closeSession(Long)` | `closeSession_nonExisting` | 验证 IllegalArgumentException |
| `addMessage(Long, ...)` | `addMessage_valid` | 验证消息写入和 sequenceNo |
| `getMessages(Long)` | `getMessages_withData` | 验证返回消息列表 |
| `getMessages(Long)` | `getMessages_noData` | 验证空列表 |
| `deleteMessage(Long)` | `deleteMessage_existing` | 验证消息已删除 |
| `clearMessages(Long)` | `clearMessages_withData` | 验证消息全部清除 |

## 步骤 4：生成 setup.sql / verify.sql

### setup.sql 生成规则

读取 `.qoder/rules/it-test-common.mdc` 中的"各 Entity INSERT 模板"，按模板生成 SQL。

通用格式：

```sql
-- Copyright (c) 2020-06-29 Qoder. All rights reserved.
-- {场景说明}
DELETE FROM {child_table} WHERE create_by = 'test';
DELETE FROM {table} WHERE create_by = 'test';

INSERT INTO {table} (id, {key_fields}, create_by, update_by, created_at, updated_at)
VALUES (99001, {test_values}, 'test', 'test', 1720000000000, 1720000000000);
```

### ID 规则

| 场景 | ID 值 | 说明 |
|------|-------|------|
| 普通场景 | `99001` | 标准测试 ID |
| `listAll_withData` | `99001`, `99002` | 需要多条数据时递增 |
| `_nonExisting` | `99999` | 确保不存在的 ID |
| `delete` 或 `update` 后验证 | `99001` | 原始数据 ID |

### 测试数据值规则

| 字段类型 | 生成规则 | 示例 |
|---------|---------|------|
| String 名称类 | `test-{场景标识}` | `test-admin` |
| String 描述类 | `Test {field} for {method}` | `Test role for listAll` |
| String 状态类 | 语义值 | `ACTIVE` / `CLOSED` |
| Long FK | `99001`（引用上游表 ID） | `user.role_id = 99001` |
| String 固定字段 | `test` | 适用于非关键字段 |

### verify.sql 生成规则

```sql
SELECT '{检查点名称}' AS check_point, {字段} AS actual, '{期望值}' AS expected
FROM {table} WHERE id = 99001;
```

规则：
- 只验证**关键业务字段**（name、status、role、title 等，不验证 id、时间戳、审计字段）
- `COUNT(*)` 需要用 `CAST(COUNT(*) AS CHAR)` 转为字符串
- 每个 verify.sql 包含 1-3 个检查点

## 步骤 5：生成 IT 测试类

### Service IT 类模板

**包名：** `com.harness.business.test`
**目录：** `backend/business-test/src/test/java/com/harness/business/test/`
**类名：** `{ServiceName}IT.java`
**继承：** `AbstractBusinessIT`

```java
/*
 * Copyright (c) 2020-06-29 Qoder. All rights reserved.
 */
package com.harness.business.test;

import {entity_import};
import {service_import};
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;

import java.util.List;

import static org.junit.jupiter.api.Assertions.*;

class {ServiceName}IT extends AbstractBusinessIT {

    @Autowired
    private {ServiceName} {serviceVar};

    // ==================== {method} ====================

    @Test
    void {method}_{scenario}_should{Expect}() {
        runSetup("service/{name}/{method}_{scenario}");
        // 调用 Service 方法
        // Java 断言
        runVerify("service/{name}/{method}_{scenario}");
    }
}
```

### 各方法模式代码模板

#### `listAll()` / `findAll()`

```java
@Test
void listAll_withData_shouldReturnAll() {
    runSetup("service/{name}/listAll_withData");
    var result = {service}.listAll();
    assertFalse(result.isEmpty());
    runVerify("service/{name}/listAll_withData");
}

@Test
void listAll_noData_shouldReturnEmptyList() {
    var result = {service}.listAll();
    assertTrue(result.isEmpty());
}
```

#### `getById(Long)` / `findById(Long)`

```java
@Test
void getById_existing_shouldReturnEntity() {
    runSetup("service/{name}/getById_existing");
    var result = {service}.getById(99001L);
    assertNotNull(result);
    assertEquals("{expected_name}", result.getName());
    runVerify("service/{name}/getById_existing");
}

@Test
void getById_nonExisting_shouldReturnNull() {
    var result = {service}.getById(99999L);
    assertNull(result);
}
```

#### `create(...)`

```java
@Test
void create_valid_shouldInsertAndReturnEntity() {
    runSetup("service/{name}/create_valid");
    var result = {service}.create({params});
    assertNotNull(result.getId());
    assertEquals("{expected}", result.getName());
    runVerify("service/{name}/create_valid");
}
```

#### `update(Long, ...)`

```java
@Test
void update_existing_shouldUpdateAndReturnEntity() {
    runSetup("service/{name}/update_existing");
    var result = {service}.update(99001L, {params});
    assertEquals("{updated}", result.getName());
    runVerify("service/{name}/update_existing");
}

@Test
void update_nonExisting_shouldThrowException() {
    assertThrows(IllegalArgumentException.class,
        () -> {service}.update(99999L, {params}));
}
```

#### `delete(Long)` / `deleteById(Long)`

```java
@Test
void delete_existing_shouldRemoveFromDatabase() {
    runSetup("service/{name}/delete_existing");
    {service}.delete(99001L);
    runVerify("service/{name}/delete_existing");
}
```

## 步骤 6：合规校验

读取 `.qoder/rules/it-test-common.mdc` 和 `.qoder/rules/it-service-test-validate.mdc`，逐项校验所有已生成文件：

1. **目录结构** — 接口类型目录（`service/`）、服务名格式、方法目录格式
2. **setup.sql** — 版权注释、幂等 DELETE、ID >= 99000、审计字段固定值
3. **verify.sql** — check_point/actual/expected 三列、COUNT CAST
4. **IT 类** — 包名 `com.harness.business.test`、基类 `AbstractBusinessIT`、方法命名、禁止注解

**校验不通过时**：读取 rule 中对应项的"不通过处理"列 → 按指引修复 → 重新校验。
反复直到所有检查项通过，再进入步骤 7。

## 步骤 7：编译验证

```bash
cd backend && mvn test-compile -pl harness-business-test -am
```

## 完整示例

### 为 RoleService 生成全部测试

**指令：** `为 RoleService 生成所有测试`

**分析结果：**
```
类: com.harness.business.service.RoleService
Entity: RoleEntity → 表: role
依赖: 无上游表
方法:
  listAll()     → List<RoleEntity>     → listAll_withData, listAll_noData
  getById(Long) → RoleEntity           → getById_existing, getById_nonExisting
  create(String, String) → RoleEntity  → create_valid
  update(Long, String, String) → RoleEntity → update_existing, update_nonExisting
  delete(Long)  → void                 → delete_existing
```

**生成文件：**
```
business-test/src/test/resources/testcases/service/role-service/
├── clean.sql
├── listAll_withData/setup.sql + verify.sql
├── listAll_noData/                   # 无需 setup/verify
├── create_valid/setup.sql + verify.sql
├── getById_existing/setup.sql + verify.sql
├── getById_nonExisting/              # 无需 setup/verify
├── update_existing/setup.sql + verify.sql
├── update_nonExisting/               # 无需 setup/verify
└── delete_existing/setup.sql + verify.sql

business-test/src/test/java/.../business/test/RoleServiceIT.java  [全量覆盖]
```

## 输出文件

| 类型 | 路径 |
|------|------|
| Service IT 类 | `backend/business-test/src/test/java/com/harness/business/test/{Name}IT.java` |
| Service SQL | `backend/business-test/src/test/resources/testcases/service/{name}/` |
