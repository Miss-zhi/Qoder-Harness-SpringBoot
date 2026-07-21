---
name: create-component
description: 创建一个新的业务组件模块，包含完整的 interfaces/implementations 两层结构。当需要封装独立业务领域时触发。
---

# create-component

## 目的
创建一个新的业务组件模块，包含 interfaces / implementations 两层结构。

## 前置规范
**必须先读取并严格遵循** `.qoder/rules/java-component-layer.mdc`

## 工作流
1. 确认组件名称（小写，如 notification）和职责描述
2. 生成 pom.xml（依赖 domain）
3. 生成 Service 接口（interfaces 层，public）
4. 生成 Service 实现（implementations 层，package-private）
5. 生成 DTO（interfaces/dto 层，public）
6. 更新父 pom.xml 注册模块

## 输出文件

| 文件 | 路径 |
|------|------|
| pom.xml | `backend/component-{name}/pom.xml` |
| Service 接口 | `backend/component-{name}/src/main/java/com/harness/component/{name}/interfaces/{Name}Service.java` |
| Service 实现 | `backend/component-{name}/src/main/java/com/harness/component/{name}/implementations/{Name}ServiceImpl.java` |
| DTO | `backend/component-{name}/src/main/java/com/harness/component/{name}/interfaces/dto/{Name}DTO.java` |

## 约束
- 实现类必须是 package-private（不加 public）
- 接口和 DTO 必须是 public
- 组件可以依赖 domain 和 framework
- 依赖其他组件时仅允许通过 interfaces 层
- 生成后需在父 pom.xml 中注册模块
- 必须包含版权注释
