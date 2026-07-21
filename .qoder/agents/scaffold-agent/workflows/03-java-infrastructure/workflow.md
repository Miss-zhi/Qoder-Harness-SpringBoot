# 工作流 3：生成 Java 基础设施

## 目标
创建启动类、统一响应、异常处理、实体基类、分页对象、元组工具、测试基类。

## 输入变量
`targetDir`, `groupId`, `projectName`, `displayName`, `packagePath`, `dbName`, `date`, `copyrightJava`, `copyrightHash`

## 产出物（14 个文件）

| 文件 | 说明 |
|------|------|
| `{Project}Application.java` | Spring Boot 启动类 |
| `common/ApiResponse.java` | 统一 API 响应 |
| `common/ApiRequestException.java` | 请求参数异常 |
| `common/GlobalExceptionHandler.java` | 全局异常处理器 |
| `common/BaseEntity.java` | 实体基类 |
| `common/PageQuery.java` | 分页请求参数 |
| `common/PageResult.java` | 分页返回结果 |
| `framework/Result.java` | 统一结果工具 |
| `framework/truple/Tuple2.java` | 二元组 |
| `business/test/AbstractBusinessIT.java` | 服务测试基类 |
| (business-test) `application.yml` | 测试数据库配置 |
| `architecture/LayerDependencyTest.java` | ArchUnit 分层依赖测试（5 条规则） |
| `architecture/CodeQualityTest.java` | ArchUnit 代码质量/安全测试（5 条规则） |
| (backend-test) `archunit.properties` | `failOnEmptyShould=false`（空包休眠，有类自动强制） |

## 设计要点
- magic number 均已常量化（如 CODE_SUCCESS=200、DEFAULT_PAGE_SIZE=20），通过 Checkstyle MagicNumber 校验
- ArchUnit 测试含 `${env.VAR}` 字面量，脚本用单引号 here-string + token 替换避免 PowerShell 误解析
- 全部文件用 Write-Utf8【无 BOM】写入，版权头单一日期

## 验证方法
```powershell
Get-ChildItem "$targetDir\backend" -Filter "*.java" -Recurse | Select-Object FullName
```
确认启动类和 ApiResponse.java 存在。
