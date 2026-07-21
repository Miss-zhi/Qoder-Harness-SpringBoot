# 工作流 1：创建目录结构

## 目标
创建完整的后端多模块 + 前端 4 层 + 文档目录树。

## 输入变量
| 变量 | 说明 |
|------|------|
| `targetDir` | 输出目录 |
| `packagePath` | Java 包路径（如 `com\crm`） |

## 产出物
约 28 个空目录，包括：

### 后端模块目录
| 路径 | 说明 |
|------|------|
| `backend/api/src/main/java/{packagePath}/api/common` | API 层公共类 |
| `backend/api/src/main/java/{packagePath}/api/controller` | REST 控制器 |
| `backend/api/src/main/java/{packagePath}/api/form` | 请求表单 |
| `backend/api/src/main/resources` | 配置文件 |
| `backend/domain/src/main/java/{packagePath}/domain/common` | 领域公共类 |
| `backend/domain/src/main/java/{packagePath}/domain/entity` | 数据实体 |
| `backend/domain/src/main/java/{packagePath}/domain/mapper` | MyBatis Mapper |
| `backend/domain/src/main/java/{packagePath}/domain/extra/DO` | 复杂查询结果 |
| `backend/domain/src/main/java/{packagePath}/domain/extra/mapper` | 复杂查询 Mapper |
| `backend/business/src/main/java/{packagePath}/business/service/impl` | 业务服务 |
| `backend/framework/src/main/java/{packagePath}/framework/truple` | 工具类 |
| `backend/business-test/src/test/java/{packagePath}/business/test` | 服务测试 |
| `backend/business-test/src/test/resources/testcases` | 测试 SQL |
| `backend/backend-test/src/test/java/{packagePath}/backend/test` | API 测试 |
| `backend/backend-test/src/test/java/{packagePath}/architecture` | ArchUnit 架构测试（L2 机器强制层） |
| `backend/backend-test/src/test/resources` | archunit.properties |
| `backend/component-test/src/test/java/{packagePath}/component/test` | 组件测试 |
| `backend/component-test/src/test/resources` | 测试配置 |
| `backend/config/checkstyle` | Checkstyle 规则配置（L2 机器强制层） |

### 前端 4 层目录
| 路径 | 说明 |
|------|------|
| `web/src/app` | 入口 + 路由 |
| `web/src/infra` | 基础设施（axios） |
| `web/src/service` | API 调用层 |
| `web/src/ui/pages` | 页面组件 |
| `web/src/ui/components` | 通用组件 |

### 文档目录
| 路径 | 说明 |
|------|------|
| `Documents/Sql变更` | 数据库变更脚本 |
| `Documents/需求分析/需求` | 需求文档 |
| `Documents/测试报告/Service测试` | 测试报告 |

### 机器强制层（L2）目录
| 路径 | 说明 |
|------|------|
| `.github/workflows` | GitHub Actions CI 工作流 |

## 验证方法
```powershell
Get-ChildItem $targetDir -Depth 3 -Directory | Select-Object FullName
```
确认关键目录（如 api/controller、web/src/app、Documents/Sql变更）存在。
