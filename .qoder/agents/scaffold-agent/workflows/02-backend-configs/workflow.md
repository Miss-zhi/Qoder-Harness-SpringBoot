# 工作流 2：生成后端配置文件

## 目标
创建父 pom.xml + 各子模块 pom.xml + application.yml + Checkstyle 规则，建立带机器强制质量门的 Maven 多模块骨架。

## 输入变量
`targetDir`, `groupId`, `artifactId`, `displayName`, `dbName`, `port`, `date`, `copyrightHtml`, `copyrightHash`, `archunitVersion`, `checkstyleVersion`, `checkstylePluginVer`, `jacocoVersion`

## 产出物

| 文件 | 路径 |
|------|------|
| 父 pom.xml | `backend/pom.xml` |
| api/pom.xml | `backend/api/pom.xml` |
| domain/pom.xml | `backend/domain/pom.xml` |
| business/pom.xml | `backend/business/pom.xml` |
| framework/pom.xml | `backend/framework/pom.xml` |
| business-test/pom.xml | `backend/business-test/pom.xml` |
| backend-test/pom.xml | `backend/backend-test/pom.xml` |
| application.yml | `backend/api/src/main/resources/application.yml` |
| checkstyle.xml | `backend/config/checkstyle/checkstyle.xml` |

## 设计要点
- 父 pom 管理所有公共依赖版本（Spring Boot 3.2.0, MyBatis 3.0.3, MySQL 8.0.33）
- 父 pom 挂载 **Checkstyle**（绑定 verify、configLocation 指向 `config/checkstyle/checkstyle.xml`；含行数/方法/参数/嵌套/圈复杂度/NPath/命名规范）+ **JaCoCo**（prepare-agent + report + check：业务代码行覆盖率 ≥85% 硬门禁，已排除样板代码）
- backend-test 模块加入 **ArchUnit**（`archunit-junit5` test 依赖）
- 各子模块只声明自己需要的依赖，版本由父 pom dependencyManagement 统一管理
- 所有 pom / yml 文件顶部含版权头，统一用 Write-Utf8【无 BOM】写入

## 验证方法
```powershell
Get-ChildItem "$targetDir\backend" -Filter pom.xml -Recurse | Select-Object FullName
Test-Path "$targetDir\backend\api\src\main\resources\application.yml"
```
