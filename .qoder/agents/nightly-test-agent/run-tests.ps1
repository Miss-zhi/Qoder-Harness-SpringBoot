# Copyright (c) 2020-06-29 Qoder. All rights reserved.

<#
.SYNOPSIS
    Harness 夜间自动测试脚本 - 执行所有测试用例并生成报告
.DESCRIPTION
    运行后端所有单元测试和集成测试，解析 Maven surefire/failsafe XML 报告，
    生成 Markdown 格式的综合与分模块测试报告。
.PARAMETER ProjectDir
    Harness 项目根目录，默认 D:\DEV\CODE\Harness
.PARAMETER RetentionDays
    报告保留天数，默认 30 天
#>

param(
    [string]$ProjectDir = "D:\DEV\CODE\Harness",
    [int]$RetentionDays = 30
)

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$reportDate = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
$backendDir = Join-Path $ProjectDir "backend"
$reportBase = Join-Path $ProjectDir "Documents" "测试报告"

# 目录映射：模块名 -> 报告子目录
$moduleMap = @{
    "backend-test"     = "API测试"
    "business-test"    = "Service测试"
    "component-test"   = "Component测试"
}

# 确保所有报告目录存在
foreach ($subDir in $moduleMap.Values) {
    $null = New-Item -ItemType Directory -Force -Path (Join-Path $reportBase $subDir)
}
$null = New-Item -ItemType Directory -Force -Path (Join-Path $reportBase "单元测试")
$summaryDir = Join-Path $reportBase "综合测试"

# ============================================================
# 辅助函数：解析 surefire/failsafe XML 报告
# ============================================================
function Parse-TestReportXml {
    param([string]$XmlPath)

    if (-not (Test-Path $XmlPath)) { return $null }

    try {
        [xml]$xml = Get-Content $XmlPath -Encoding UTF8
        $suite = $xml.testsuite
        if (-not $suite) { return $null }

        $className = $suite.name
        $shortName = $className.Split('.')[-1]
        $total = [int]$suite.tests
        $failures = [int]$suite.failures
        $errors = [int]$suite.errors
        $skipped = [int]$suite.skipped
        $time = [double]$suite.time
        $passed = $total - $failures - $errors - $skipped

        $failedCases = @()
        if ($suite.testcase) {
            foreach ($tc in $suite.testcase) {
                $hasFailure = $tc.failure -or $tc.error
                if ($hasFailure) {
                    $failedCases += [PSCustomObject]@{
                        Name    = $tc.name
                        Type    = if ($tc.error) { "ERROR" } else { "FAILURE" }
                        Message = if ($tc.failure) { $tc.failure.InnerText } else { $tc.error.InnerText }
                    }
                }
            }
        }

        return [PSCustomObject]@{
            ClassName     = $className
            ShortName     = $shortName
            Total         = $total
            Passed        = $passed
            Failures      = $failures
            Errors        = $errors
            Skipped       = $skipped
            Time          = $time
            FailedCases   = $failedCases
            HasFailure    = ($failures -gt 0 -or $errors -gt 0)
            XmlPath       = $XmlPath
        }
    }
    catch {
        Write-Warning "解析 XML 失败: $XmlPath, $_"
        return $null
    }
}

# ============================================================
# 辅助函数：收集指定模块目录下的 XML 报告
# ============================================================
function Collect-TestReports {
    param([string]$ModuleDir, [string]$ReportType)  # ReportType: "surefire-reports" or "failsafe-reports"

    $targetDir = Join-Path $ModuleDir "target" $ReportType
    if (-not (Test-Path $targetDir)) { return @() }

    $results = @()
    foreach ($xmlFile in Get-ChildItem -Path $targetDir -Filter "TEST-*.xml") {
        $parsed = Parse-TestReportXml -XmlPath $xmlFile.FullName
        if ($parsed) {
            $results += $parsed
        }
    }
    return $results
}

# ============================================================
# 辅助函数：生成模块报告 Markdown
# ============================================================
function Format-ModuleReport {
    param(
        [string]$Title,
        [string]$ModuleName,
        [string]$ExecCommand,
        [array]$TestResults,
        [string]$ReportType,
        [double]$TotalDuration
    )

    $totalTests = ($TestResults | Measure-Object -Property Total -Sum).Sum
    $totalPassed = ($TestResults | Measure-Object -Property Passed -Sum).Sum
    $totalFailures = ($TestResults | Measure-Object -Property Failures -Sum).Sum
    $totalErrors = ($TestResults | Measure-Object -Property Errors -Sum).Sum
    $totalSkipped = ($TestResults | Measure-Object -Property Skipped -Sum).Sum
    $classCount = $TestResults.Count
    $failedTests = $TestResults | Where-Object { $_.HasFailure }

    $sb = [System.Text.StringBuilder]::new()

    $null = $sb.AppendLine("# $Title")
    $null = $sb.AppendLine()
    $null = $sb.AppendLine("## 测试概要")
    $null = $sb.AppendLine()
    $null = $sb.AppendLine("| 维度 | 数值 |")
    $null = $sb.AppendLine("|------|------|")
    $null = $sb.AppendLine("| 执行时间 | $reportDate |")
    $null = $sb.AppendLine("| 测试类型 | $ReportType |")
    $null = $sb.AppendLine("| 测试模块 | $ModuleName |")
    $null = $sb.AppendLine("| 执行命令 | $ExecCommand |")
    $null = $sb.AppendLine("| 测试类总数 | $classCount |")
    $null = $sb.AppendLine("| 测试方法总数 | $totalTests |")
    $null = $sb.AppendLine("| 通过 | $totalPassed |")
    if ($totalFailures -gt 0) {
        $null = $sb.AppendLine("| 失败 | $totalFailures |")
    }
    else {
        $null = $sb.AppendLine("| 失败 | 0 |")
    }
    if ($totalErrors -gt 0) {
        $null = $sb.AppendLine("| 错误 | $totalErrors |")
    }
    if ($totalSkipped -gt 0) {
        $null = $sb.AppendLine("| 跳过 | $totalSkipped |")
    }
    $null = $sb.AppendLine("| 耗时 | $("{0:N3}" -f $TotalDuration) s |")
    $null = $sb.AppendLine()

    # 通过的测试类
    $passedResults = $TestResults | Where-Object { -not $_.HasFailure }
    if ($passedResults) {
        $null = $sb.AppendLine("### 通过的测试类")
        $null = $sb.AppendLine()
        $null = $sb.AppendLine("| 测试类 | 测试数 | 耗时 |")
        $null = $sb.AppendLine("|--------|:------:|:----:|")
        foreach ($r in $passedResults) {
            $null = $sb.AppendLine("| $($r.ShortName) | $($r.Passed)/$($r.Total) | $("{0:N3}" -f $r.Time) s |")
        }
        $null = $sb.AppendLine()
    }

    # 失败的测试类
    if ($failedTests) {
        $null = $sb.AppendLine("### 失败的测试")
        $null = $sb.AppendLine()
        foreach ($ft in $failedTests) {
            $null = $sb.AppendLine("**$($ft.ShortName)** — $($ft.Failures) 失败, $($ft.Errors) 错误")
            $null = $sb.AppendLine()
            $null = $sb.AppendLine("| 方法 | 类型 | 错误信息 |")
            $null = $sb.AppendLine("|------|:----:|---------|")
            foreach ($fc in $ft.FailedCases) {
                $msg = if ($fc.Message) { ($fc.Message -replace "`n", " " -replace "`r", "").Substring(0, [Math]::Min(200, $fc.Message.Length)) } else { "无详细错误信息" }
                $null = $sb.AppendLine("| $($fc.Name) | $($fc.Type) | $msg |")
            }
            $null = $sb.AppendLine()
        }
    }

    # 通过率
    $passRate = if ($totalTests -gt 0) { "{0:P1}" -f ($totalPassed / $totalTests) } else { "N/A" }
    $null = $sb.AppendLine("### 结论")
    $null = $sb.AppendLine()
    if ($failedTests.Count -eq 0) {
        $null = $sb.AppendLine("✅ **全部 $totalTests 个测试通过，通过率 $passRate**")
    }
    else {
        $null = $sb.AppendLine("❌ **$totalTests 个测试中 $totalPassed 个通过，$($totalFailures + $totalErrors) 个失败，通过率 $passRate**")
        $null = $sb.AppendLine()
        $null = $sb.AppendLine("> 请检查失败的测试用例并及时修复。")
    }
    $null = $sb.AppendLine()

    return $sb.ToString()
}

# ============================================================
# 辅助函数：生成综合概要报告
# ============================================================
function Format-SummaryReport {
    param(
        [array]$UnitResults,
        [hashtable]$ModuleReports  # key: moduleName, value: @{ Results, Duration }
    )

    $sb = [System.Text.StringBuilder]::new()

    $null = $sb.AppendLine("# Harness 全量测试综合报告")
    $null = $sb.AppendLine()
    $null = $sb.AppendLine("## 执行概要")
    $null = $sb.AppendLine()
    $null = $sb.AppendLine("| 维度 | 数值 |")
    $null = $sb.AppendLine("|------|------|")
    $null = $sb.AppendLine("| 执行时间 | $reportDate |")
    $null = $sb.AppendLine("| 项目 | Harness Backend |")
    $null = $sb.AppendLine("| 执行命令 | mvn verify -f backend/pom.xml |")
    $null = $sb.AppendLine()

    # 汇总统计
    $allResults = @($UnitResults)
    $totalDuration = 0.0
    foreach ($key in $ModuleReports.Keys) {
        $allResults += $ModuleReports[$key].Results
        $totalDuration += $ModuleReports[$key].Duration
    }
    $totalDuration += ($UnitResults | Measure-Object -Property Time -Sum).Sum

    $grandTotal = ($allResults | Measure-Object -Property Total -Sum).Sum
    $grandPassed = ($allResults | Measure-Object -Property Passed -Sum).Sum
    $grandFailures = ($allResults | Measure-Object -Property Failures -Sum).Sum
    $grandErrors = ($allResults | Measure-Object -Property Errors -Sum).Sum
    $grandSkipped = ($allResults | Measure-Object -Property Skipped -Sum).Sum
    $grandClasses = $allResults.Count
    $failedClasses = ($allResults | Where-Object { $_.HasFailure }).Count

    $passRate = if ($grandTotal -gt 0) { "{0:P1}" -f ($grandPassed / $grandTotal) } else { "N/A" }

    $null = $sb.AppendLine("### 总体统计")
    $null = $sb.AppendLine()
    $null = $sb.AppendLine("| 指标 | 数值 |")
    $null = $sb.AppendLine("|------|------|")
    $null = $sb.AppendLine("| 测试类总数 | $grandClasses |")
    $null = $sb.AppendLine("| 测试方法总数 | $grandTotal |")
    $null = $sb.AppendLine("| 通过 | $grandPassed |")
    $null = $sb.AppendLine("| 失败 | $grandFailures |")
    $null = $sb.AppendLine("| 错误 | $grandErrors |")
    $null = $sb.AppendLine("| 跳过 | $grandSkipped |")
    $null = $sb.AppendLine("| 通过率 | $passRate |")
    $null = $sb.AppendLine("| 失败的测试类 | $failedClasses |")
    $null = $sb.AppendLine()

    # 按模块分类
    $null = $sb.AppendLine("### 模块分布")
    $null = $sb.AppendLine()
    $null = $sb.AppendLine("| 模块 | 类型 | 测试类 | 方法数 | 通过 | 失败 | 耗时 |")
    $null = $sb.AppendLine("|------|:----:|:-----:|:-----:|:----:|:----:|:----:|")

    # 单元测试
    $unitModuleStats = @{}
    foreach ($r in $UnitResults) {
        $module = ($r.ClassName -split '\.')[3]  # com.harness.{module}.xxx
        if (-not $unitModuleStats[$module]) {
            $unitModuleStats[$module] = [PSCustomObject]@{ Classes = 0; Total = 0; Passed = 0; Failures = 0; Errors = 0; Time = 0.0 }
        }
        $s = $unitModuleStats[$module]
        $s.Classes++
        $s.Total += $r.Total
        $s.Passed += $r.Passed
        $s.Failures += $r.Failures
        $s.Errors += $r.Errors
        $s.Time += $r.Time
    }
    foreach ($m in $unitModuleStats.Keys | Sort-Object) {
        $s = $unitModuleStats[$m]
        $null = $sb.AppendLine("| $m | 单元测试 | $($s.Classes) | $($s.Total) | $($s.Passed) | $($s.Failures + $s.Errors) | $("{0:N1}" -f $s.Time) s |")
    }

    # 集成测试模块
    $itModuleOrder = @("backend-test", "business-test", "component-test")
    foreach ($m in $itModuleOrder) {
        if (-not $ModuleReports.ContainsKey($m)) { continue }
        $info = $ModuleReports[$m]
        $r = $info.Results
        $total = ($r | Measure-Object -Property Total -Sum).Sum
        $passed = ($r | Measure-Object -Property Passed -Sum).Sum
        $failures = ($r | Measure-Object -Property Failures -Sum).Sum + ($r | Measure-Object -Property Errors -Sum).Sum
        $classes = $r.Count
        $d = $info.Duration
        $null = $sb.AppendLine("| $m | 集成测试 | $classes | $total | $passed | $failures | $("{0:N1}" -f $d) s |")
    }

    $null = $sb.AppendLine()

    # 失败详情
    $allFailed = $allResults | Where-Object { $_.HasFailure }
    if ($allFailed) {
        $null = $sb.AppendLine("### ⚠️ 失败详情")
        $null = $sb.AppendLine()
        foreach ($ft in $allFailed) {
            $null = $sb.AppendLine("- **$($ft.ShortName)**：$($ft.Failures) 个失败, $($ft.Errors) 个错误")
            foreach ($fc in $ft.FailedCases) {
                $msg = if ($fc.Message) { ($fc.Message -replace "`n", " " -replace "`r", "").Substring(0, [Math]::Min(150, $fc.Message.Length)) } else { "无详情" }
                $null = $sb.AppendLine("  - `$($fc.Name)`：$msg")
            }
        }
        $null = $sb.AppendLine()
    }

    # 结论
    $null = $sb.AppendLine("## 结论")
    $null = $sb.AppendLine()
    if ($allFailed.Count -eq 0) {
        $null = $sb.AppendLine("✅ **全部 $grandTotal 个测试通过，通过率 100%**")
        $null = $sb.AppendLine()
        $null = $sb.AppendLine("所有单元测试和集成测试均运行正常，系统质量良好。")
    }
    else {
        $null = $sb.AppendLine("❌ **$grandTotal 个测试中 $grandPassed 通过，$($grandFailures + $grandErrors) 个失败，通过率 $passRate**")
        $null = $sb.AppendLine()
        $null = $sb.AppendLine("请检查上方失败详情，定位并修复问题。")
    }
    $null = $sb.AppendLine()
    $null = $sb.AppendLine("---")
    $null = $sb.AppendLine()
    $null = $sb.AppendLine("*报告生成时间：$reportDate*")

    return $sb.ToString()
}

# ============================================================
# 主流程
# ============================================================
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Harness 夜间自动测试 - 开始执行" -ForegroundColor Cyan
Write-Host "  时间: $reportDate" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# 第1步：运行 mvn verify
Write-Host "[Step 1/3] 执行 Maven 测试 (mvn verify) ..." -ForegroundColor Yellow
Write-Host "  工作目录: $backendDir" -ForegroundColor Gray

$mvnStart = Get-Date
Set-Location $backendDir

# 构建命令，跳过 checkstyle 等非测试插件（如果有），仅运行测试
$mvnOutput = & mvn verify -f pom.xml 2>&1
$mvnExitCode = $LASTEXITCODE
$mvnEnd = Get-Date
$mvnDuration = ($mvnEnd - $mvnStart).TotalSeconds

if ($mvnExitCode -ne 0) {
    Write-Host "  mvn verify 返回非零退出码: $mvnExitCode" -ForegroundColor Red
    # 仍然尝试解析已生成的报告
}
else {
    Write-Host "  mvn verify 完成，退出码: 0" -ForegroundColor Green
}
Write-Host "  耗时: $("{0:N1}" -f $mvnDuration) 秒" -ForegroundColor Gray
Write-Host ""

# 第2步：收集所有 XML 测试报告
Write-Host "[Step 2/3] 解析测试报告 ..." -ForegroundColor Yellow

# 收集单元测试报告（所有模块的 surefire-reports）
$unitResults = @()
$surefireModules = @("business", "component-memory", "component-user", "component-skill", "framework", "domain", "api")
foreach ($mod in $surefireModules) {
    $modDir = Join-Path $backendDir $mod
    $results = Collect-TestReports -ModuleDir $modDir -ReportType "surefire-reports"
    $unitResults += $results
}

# 收集集成测试报告
$moduleReports = @{}
$itModules = @("backend-test", "business-test", "component-test")
foreach ($mod in $itModules) {
    $modDir = Join-Path $backendDir $mod
    $results = Collect-TestReports -ModuleDir $modDir -ReportType "failsafe-reports"
    if ($results.Count -gt 0) {
        $moduleReports[$mod] = @{
            Results  = $results
            Duration = ($results | Measure-Object -Property Time -Sum).Sum
        }
    }
}

Write-Host "  单元测试报告: $($unitResults.Count) 个" -ForegroundColor Gray
foreach ($mod in $moduleReports.Keys) {
    Write-Host "  集成测试 [$mod]: $($moduleReports[$mod].Results.Count) 个" -ForegroundColor Gray
}
Write-Host ""

# 第3步：生成报告
Write-Host "[Step 3/3] 生成测试报告 ..." -ForegroundColor Yellow

# 3a. 生成各模块报告
$moduleFileMap = @{}  # module -> file path for summary

foreach ($mod in $itModules) {
    if (-not $moduleReports.ContainsKey($mod)) { continue }
    $info = $moduleReports[$mod]
    $displayName = $moduleMap[$mod]
    $reportContent = Format-ModuleReport `
        -Title "$displayName 集成测试报告" `
        -ModuleName $mod `
        -ExecCommand "mvn verify -pl $mod -am" `
        -TestResults $info.Results `
        -ReportType "集成测试 (IT)" `
        -TotalDuration $info.Duration

    $subDir = Join-Path $reportBase $displayName
    $reportFile = Join-Path $subDir "${timestamp}-${mod}-test-report.md"
    $reportContent | Out-File -FilePath $reportFile -Encoding UTF8
    Write-Host "  ✓ $displayName -> $reportFile" -ForegroundColor Green
    $moduleFileMap[$mod] = $reportFile
}

# 3b. 生成单元测试报告（所有单元测试合并）
if ($unitResults.Count -gt 0) {
    $unitDuration = ($unitResults | Measure-Object -Property Time -Sum).Sum
    $unitReportContent = Format-ModuleReport `
        -Title "单元测试报告" `
        -ModuleName "business / component-memory / component-user / component-skill / framework / domain / api" `
        -ExecCommand "mvn test (surefire)" `
        -TestResults $unitResults `
        -ReportType "单元测试" `
        -TotalDuration $unitDuration

    $unitReportFile = Join-Path (Join-Path $reportBase "单元测试") "${timestamp}-unit-test-report.md"
    $unitReportContent | Out-File -FilePath $unitReportFile -Encoding UTF8
    Write-Host "  ✓ 单元测试 -> $unitReportFile" -ForegroundColor Green
}

# 3c. 生成综合报告
$summaryContent = Format-SummaryReport -UnitResults $unitResults -ModuleReports $moduleReports
$summaryDirPath = Join-Path $reportBase "综合测试"
$null = New-Item -ItemType Directory -Force -Path $summaryDirPath
$summaryFile = Join-Path $summaryDirPath "${timestamp}-综合测试报告.md"
$summaryContent | Out-File -FilePath $summaryFile -Encoding UTF8
Write-Host "  ✓ 综合测试 -> $summaryFile" -ForegroundColor Green
Write-Host ""

# 第4步：清理过期报告
Write-Host "[Cleanup] 清理 $RetentionDays 天前的旧报告 ..." -ForegroundColor Yellow
$cutoff = (Get-Date).AddDays(-$RetentionDays)
$cleaned = 0
foreach ($subDir in @("API测试", "Service测试", "Component测试", "单元测试", "综合测试")) {
    $dir = Join-Path $reportBase $subDir
    if (Test-Path $dir) {
        $oldFiles = Get-ChildItem -Path $dir -Filter "*.md" | Where-Object { $_.LastWriteTime -lt $cutoff }
        foreach ($f in $oldFiles) {
            Remove-Item -Path $f.FullName -Force
            $cleaned++
        }
    }
}
Write-Host "  已清理 $cleaned 个过期报告文件" -ForegroundColor Gray
Write-Host ""

# ============================================================
# 完成
# ============================================================
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  测试执行完成!" -ForegroundColor Cyan
Write-Host "  综合报告: $summaryFile" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

# 如果 mvn 失败，返回非零退出码
if ($mvnExitCode -ne 0) {
    exit $mvnExitCode
}
