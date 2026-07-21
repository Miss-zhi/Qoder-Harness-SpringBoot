# ============================================================
# Step 5：包路径与基础设施验证（只读检查）
# 变量来源：run.ps1 已 dot-source vars.ps1（$targetDir/$packagePath 等）
# ============================================================

$pkg = $packagePath
$pn = $projectName

Write-Host "包路径验证：$pkg"
Write-Host ""

# ── 核心基础设施文件 ──
$checkFiles = @(
    "$targetDir\backend\api\src\main\java\$pkg\api\${pn}Application.java",
    "$targetDir\backend\api\src\main\java\$pkg\api\common\ApiResponse.java",
    "$targetDir\backend\api\src\main\java\$pkg\api\common\GlobalExceptionHandler.java",
    "$targetDir\backend\domain\src\main\java\$pkg\domain\common\BaseEntity.java",
    "$targetDir\backend\domain\src\main\java\$pkg\domain\common\PageQuery.java",
    "$targetDir\backend\framework\src\main\java\$pkg\framework\Result.java",
    "$targetDir\backend\framework\src\main\java\$pkg\framework\truple\Tuple2.java",
    "$targetDir\backend\business-test\src\test\java\$pkg\business\test\AbstractBusinessIT.java"
)

$allOk = $true
$okCount = 0
foreach ($f in $checkFiles) {
    $exists = Test-Path $f
    if ($exists) { $okCount++ } else { $allOk = $false }
    Write-Host "  $(if ($exists) { '✓' } else { '✗' }) $($f.Substring($targetDir.Length + 1))"
}

Write-Host ""
Write-Host "── 机器强制层（L2）资产 ──"

# ── 机器强制层文件（ArchUnit / Checkstyle / CI） ──
$qualityFiles = @(
    "$targetDir\backend\backend-test\src\test\java\$pkg\architecture\LayerDependencyTest.java",
    "$targetDir\backend\backend-test\src\test\java\$pkg\architecture\CodeQualityTest.java",
    "$targetDir\backend\backend-test\src\test\resources\archunit.properties",
    "$targetDir\backend\config\checkstyle\checkstyle.xml"
)

$qOkCount = 0
foreach ($f in $qualityFiles) {
    $exists = Test-Path $f
    if ($exists) { $qOkCount++ } else { $allOk = $false }
    Write-Host "  $(if ($exists) { '✓' } else { '✗' }) $($f.Substring($targetDir.Length + 1))"
}

Write-Host ""
$totalFiles = (Get-ChildItem "$targetDir\backend" -Filter "*.java" -Recurse | Measure-Object).Count
Write-Host "Java 文件总数：$totalFiles"
Write-Host "基础设施文件：$okCount / $($checkFiles.Count) 验证通过"
Write-Host "机器强制层：$qOkCount / $($qualityFiles.Count) 验证通过"

if (-not $allOk) {
    Write-Host "警告：部分文件缺失，请检查上面的 ✗ 标记"
}
