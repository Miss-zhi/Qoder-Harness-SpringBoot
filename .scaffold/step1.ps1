# ============================================================
# Step 1：创建目录结构
# 变量来源：run.ps1 已 dot-source vars.ps1（$targetDir/$packagePath 等）
# ============================================================

$pkg = $packagePath

# 后端模块
$backendDirs = @(
    "backend\api\src\main\java\$pkg\api\common",
    "backend\api\src\main\java\$pkg\api\controller",
    "backend\api\src\main\java\$pkg\api\form",
    "backend\api\src\main\resources",
    "backend\domain\src\main\java\$pkg\domain\common",
    "backend\domain\src\main\java\$pkg\domain\entity",
    "backend\domain\src\main\java\$pkg\domain\mapper",
    "backend\domain\src\main\java\$pkg\domain\extra\DO",
    "backend\domain\src\main\java\$pkg\domain\extra\mapper",
    "backend\business\src\main\java\$pkg\business\service\impl",
    "backend\framework\src\main\java\$pkg\framework\truple",
    "backend\business-test\src\test\java\$pkg\business\test",
    "backend\business-test\src\test\resources\testcases",
    "backend\backend-test\src\test\java\$pkg\backend\test",
    "backend\backend-test\src\test\java\$pkg\architecture",
    "backend\backend-test\src\test\resources",
    "backend\component-test\src\test\java\$pkg\component\test",
    "backend\component-test\src\test\resources",
    # 机器强制层（L2）：Checkstyle 规则配置目录
    "backend\config\checkstyle"
)

# 前端 4 层
$webDirs = @(
    "web\src\app",
    "web\src\infra",
    "web\src\service",
    "web\src\ui\pages",
    "web\src\ui\components"
)

# 文档
$docDirs = @(
    "Documents\Sql变更",
    "Documents\需求分析\需求",
    "Documents\测试报告\Service测试"
)

# CI（L2）：GitHub Actions 工作流目录
$ciDirs = @(
    ".github\workflows"
)

# 全部创建
$allDirs = $backendDirs + $webDirs + $docDirs + $ciDirs
$count = 0
foreach ($dir in $allDirs) {
    $fullPath = Join-Path $targetDir $dir
    New-Item -ItemType Directory -Path $fullPath -Force | Out-Null
    $count++
    Write-Host "  OK $dir"
}

Write-Host ""
Write-Host "目录结构创建完成，共 $count 个目录"
