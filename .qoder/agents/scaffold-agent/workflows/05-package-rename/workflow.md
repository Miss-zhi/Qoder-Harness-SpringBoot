# 工作流 5：包路径与基础设施验证

## 目标
验证所有 Java 文件是否在正确的包路径下，并检查机器强制层（L2）资产是否齐全。

## 输入变量
`targetDir`, `packagePath`, `projectName`

## 说明
模板在写入时已使用正确的包路径（`$packagePath`），无需重命名。本步骤仅做只读验证：
- 核心基础设施文件（启动类 / ApiResponse / BaseEntity / Result / 测试基类 等）
- 机器强制层（L2）资产：ArchUnit 两个测试类、archunit.properties、checkstyle.xml

> 注：ci.yml 由工作流 6 生成，本步不检查。

## 验证方法
```powershell
# 检查启动类是否在正确路径
Test-Path "$targetDir\backend\api\src\main\java\$packagePath\api\*Application.java"

# 检查关键基础设施类
Test-Path "$targetDir\backend\api\src\main\java\$packagePath\api\common\ApiResponse.java"
Test-Path "$targetDir\backend\domain\src\main\java\$packagePath\domain\common\BaseEntity.java"
Test-Path "$targetDir\backend\framework\src\main\java\$packagePath\framework\Result.java"

# 统计 Java 文件总数
Get-ChildItem "$targetDir\backend" -Filter "*.java" -Recurse | Measure-Object | Select-Object Count
```
