---
name: create-api-it-test
description: Generates API-layer integration tests (IT) for the backend-test module, following the three-layer test directory convention with setup.sql/verify.sql data management. Covers CRUD endpoints with happy-path, error-path, parameter-validation, and edge-case scenarios.
---

# create-api-it-test

## 目的

根据 Controller 类的方法签名，自动生成 API 层集成测试用例，输出到 `backend-test` 模块，继承 `AbstractApiIT`。

## 前置规范

必须先读取以下文件：
- `.qoder/rules/api-restful.mdc` — RESTful API 命名规范
- `.qoder/rules/it-test-common.mdc` — 通用合规校验规则（目录结构、SQL 格式等）
- `.qoder/rules/it-api-test-validate.mdc` — API IT 专属校验规则

## 工作流

```
接收指令（Controller + 可选方法名）
    ↓
步骤 1：读取目标 Controller 类，解析端点方法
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
| "为 XxxController 生成测试" | 生成所有端点方法的测试 |
| "为 XxxController 的 create 方法生成测试" | 仅生成 create 方法对应的场景 |
| "为 XxxController 生成测试，排除 delete" | 生成除 delete 外所有方法 |

当用户指定单个方法时：
1. IT 类仍**全量生成**（含该方法 + 其他已分析方法的测试）
2. SQL 目录仅生成该方法的 `setup.sql` / `verify.sql`
3. 若 IT 类已存在，按全量模式重写（包含所有已分析方法）

## 步骤 1：解析 Controller 类

Controller 类在 `com.harness.api.controller` 包下。

| 信息 | 获取方式 |
|------|---------|
| Base URL | `@RequestMapping` 值 |
| 端点方法 | `@GetMapping` / `@PostMapping` / `@PutMapping` / `@DeleteMapping` |
| 路径参数 | `@PathVariable` 标注的参数 |
| 请求体 | `@RequestBody` 标注的参数及其 Form 类 |
| 返回类型 | `ApiResponse<Entity>` 中的 Entity |

### 方法名与 URL 路径推导

对于 Controller，URL 路径 = `base` + `methodMapping`：

```
@RestController
@RequestMapping("/api/roles")
public class RoleController {
    @GetMapping            → GET  /api/roles
    @GetMapping("/{id}")   → GET  /api/roles/{id}
    @PostMapping           → POST /api/roles
    @PutMapping("/{id}")   → PUT  /api/roles/{id}
    @DeleteMapping("/{id}")→ DEL  /api/roles/{id}
    @PutMapping("/{id}/close") → PUT /api/roles/{id}/close
}
```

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

### 关键字段推断

读取 Entity 类中的字段声明，排除 BaseEntity 字段（`id`, `createdAt`, `updatedAt`, `createBy`, `updateBy`），仅填充关键业务字段。

### 时间戳与审计字段

所有 setup.sql 统一使用固定值：
```
create_by = 'test', update_by = 'test', created_at = 1720000000000, updated_at = 1720000000000
```

## 步骤 3：生成方法→场景映射

### 标准 CRUD 端点

| 方法模式 | HTTP | 场景 | 需要 setup | 需要 verify | 说明 |
|---------|------|------|:----------:|:----------:|------|
| `listAll()` / `findAll()` | GET | `listAll_withData` | ✅ | ✅ | 准备 2 条数据，验证返回数量和关键字段 |
| `listAll()` / `findAll()` | GET | `listAll_noData` | ❌ | ❌ | 不准备数据，验证空列表 |
| `getById(Long)` | GET /{id} | `getById_existing` | ✅ | ✅ | 准备 1 条数据，验证关键字段 |
| `getById(Long)` | GET /{id} | `getById_nonExisting` | ❌ | ❌ | 用 99999 ID，验证 null 返回 |
| `create(@RequestBody)` | POST | `create_valid` | ✅（仅清理） | ✅ | 调用 create，验证写入的关键字段 |
| `update(Long, @RequestBody)` | PUT /{id} | `update_existing` | ✅ | ✅ | 准备数据，调用 update，验证字段变更 |
| `delete(Long)` | DELETE /{id} | `delete_existing` | ✅ | ✅ | 准备数据，调用 delete，验证已删除 |

### 自定义业务端点

| 端点方法 | 场景 | 说明 |
|---------|------|------|
| `closeSession(@PathVariable Long)` | `closeSession_active` | 准备 ACTIVE 状态数据，验证变为 CLOSED |
| `addMessage(@PathVariable Long, @RequestBody)` | `addMessage_valid` | 验证消息写入和 sequenceNo |
| `getMessages(@PathVariable Long)` | `getMessages_withData` | 验证返回消息列表 |
| `getMessages(@PathVariable Long)` | `getMessages_noData` | 验证空列表 |
| `deleteMessage(@PathVariable Long)` | `deleteMessage_existing` | 验证消息已删除 |
| `clearMessages(@PathVariable Long)` | `clearMessages_withData` | 验证消息全部清除 |

### 参数校验场景

通过 grep Controller 方法中的 `throw new ApiRequestException` 推断校验的字段：

| 方法 | 场景 | 说明 |
|------|------|------|
| `create(@RequestBody Form)` | `create_emptyXxx` | 传空必填字段，验证 4xx 响应 |
| `update(@RequestBody Form)` | `update_emptyXxx` | 同上 |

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

### Controller IT 类模板

**包名：** `com.harness.backend.test`
**目录：** `backend/backend-test/src/test/java/com/harness/backend/test/`
**类名：** `{Name}ApiIT.java`
**继承：** `AbstractApiIT`

```java
/*
 * Copyright (c) 2020-06-29 Qoder. All rights reserved.
 */
package com.harness.backend.test;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.Test;

import java.util.Map;

import static org.junit.jupiter.api.Assertions.*;

class {Name}ApiIT extends AbstractApiIT {

    private static final String BASE = "{baseUrl}";
    private static final ObjectMapper MAPPER = new ObjectMapper();

    // ==================== {method} ====================

    @Test
    void {method}_{scenario}_should{Expect}() throws Exception {
        runSetup("api/{name}/{method}_{scenario}");
        // restTemplate 调用
        // JSON 断言
        runVerify("api/{name}/{method}_{scenario}");
    }
}
```

### 各方法模式代码模板

#### Controller GET（list）

```java
@Test
void listAll_withData_shouldReturnAll() throws Exception {
    runSetup("api/{name}/listAll_withData");
    var response = restTemplate.getForEntity(url(BASE), String.class);
    assertEquals(200, response.getStatusCode().value());
    JsonNode root = MAPPER.readTree(response.getBody());
    assertEquals(200, root.get("code").asInt());
    assertTrue(root.get("data").isArray());
    assertTrue(root.get("data").size() > 0);
    runVerify("api/{name}/listAll_withData");
}

@Test
void listAll_noData_shouldReturnEmptyList() throws Exception {
    var response = restTemplate.getForEntity(url(BASE), String.class);
    JsonNode root = MAPPER.readTree(response.getBody());
    assertEquals(0, root.get("data").size());
}
```

#### Controller GET `/{id}`

```java
@Test
void getById_existing_shouldReturnEntity() throws Exception {
    runSetup("api/{name}/getById_existing");
    var response = restTemplate.getForEntity(url(BASE + "/99001"), String.class);
    assertEquals(200, response.getStatusCode().value());
    JsonNode root = MAPPER.readTree(response.getBody());
    assertEquals(200, root.get("code").asInt());
    assertEquals("{expected}", root.get("data").get("name").asText());
    runVerify("api/{name}/getById_existing");
}

@Test
void getById_nonExisting_shouldReturnNull() throws Exception {
    var response = restTemplate.getForEntity(url(BASE + "/99999"), String.class);
    JsonNode root = MAPPER.readTree(response.getBody());
    assertNull(root.get("data"));
}
```

#### Controller POST

```java
@Test
void create_valid_shouldInsertAndReturnEntity() throws Exception {
    runSetup("api/{name}/create_valid");
    var request = Map.of("name", "{value}", "description", "{value}");
    var response = restTemplate.postForEntity(url(BASE), request, String.class);
    assertEquals(200, response.getStatusCode().value());
    JsonNode root = MAPPER.readTree(response.getBody());
    assertEquals(200, root.get("code").asInt());
    assertEquals("{value}", root.get("data").get("name").asText());
    runVerify("api/{name}/create_valid");
}

@Test
void create_emptyName_shouldReturnClientError() throws Exception {
    var request = Map.of("name", "", "description", "Invalid");
    var response = restTemplate.postForEntity(url(BASE), request, String.class);
    assertTrue(response.getStatusCode().is4xxClientError()
            || response.getStatusCode().is5xxServerError());
}
```

#### Controller PUT `/{id}`

```java
@Test
void update_existing_shouldUpdateAndReturnEntity() throws Exception {
    runSetup("api/{name}/update_existing");
    var request = Map.of("name", "updated", "description", "Updated");
    restTemplate.put(url(BASE + "/99001"), request);
    var response = restTemplate.getForEntity(url(BASE + "/99001"), String.class);
    JsonNode root = MAPPER.readTree(response.getBody());
    assertEquals("updated", root.get("data").get("name").asText());
    runVerify("api/{name}/update_existing");
}
```

#### Controller DELETE `/{id}`

```java
@Test
void delete_existing_shouldRemoveFromDatabase() throws Exception {
    runSetup("api/{name}/delete_existing");
    restTemplate.delete(url(BASE + "/99001"));
    var response = restTemplate.getForEntity(url(BASE + "/99001"), String.class);
    JsonNode root = MAPPER.readTree(response.getBody());
    assertNull(root.get("data"));
    runVerify("api/{name}/delete_existing");
}
```

## 步骤 6：合规校验

读取 `.qoder/rules/it-test-common.mdc` 和 `.qoder/rules/it-api-test-validate.mdc`，逐项校验所有已生成文件：

1. **目录结构** — 接口类型目录（`api/`）、服务名格式、方法目录格式
2. **setup.sql** — 版权注释、幂等 DELETE、ID >= 99000、审计字段固定值
3. **verify.sql** — check_point/actual/expected 三列、COUNT CAST
4. **IT 类** — 包名 `com.harness.backend.test`、基类 `AbstractApiIT`、方法命名、禁止注解

**校验不通过时**：读取 rule 中对应项的"不通过处理"列 → 按指引修复 → 重新校验。
反复直到所有检查项通过，再进入步骤 7。

## 步骤 7：编译验证

```bash
cd backend && mvn test-compile -pl harness-backend-test -am
```

## 完整示例

### 为 SkillController 的 create 端点生成测试

**指令：** `为 SkillController 的 create 方法生成测试`

**分析结果：**
```
类: com.harness.api.controller.SkillController
Base URL: /api/skills
方法: create(@RequestBody SkillCreateForm)
Form 字段: name (String), description (String), category (String), content (String)
校验: form.getName() == null || form.getName().isEmpty() → create_emptyName
```

**生成文件：**
```
backend-test/src/test/resources/testcases/api/skill/
├── clean.sql
├── create_valid/setup.sql + verify.sql
└── create_emptyName/  [空目录，无 SQL]

backend-test/src/test/java/.../backend/test/SkillApiIT.java  [全量覆盖]
```

## 输出文件

| 类型 | 路径 |
|------|------|
| Controller IT 类 | `backend/backend-test/src/test/java/com/harness/backend/test/{Name}ApiIT.java` |
| Controller SQL | `backend/backend-test/src/test/resources/testcases/api/{name}/` |
