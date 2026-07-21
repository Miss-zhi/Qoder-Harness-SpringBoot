# ============================================================
# Scaffold - 编排器（唯一入口）
# ============================================================
# 用法：
#   1. 编辑 vars.ps1 的【① 项目参数】区块
#   2. 在本目录执行： powershell -ExecutionPolicy Bypass -File .\run.ps1
#
# 机制：先 dot-source vars.ps1（定义全局参数、派生变量、Write-Utf8），
#       再按顺序 dot-source step1..6。所有 step 共享同一作用域，
#       无需在各自脚本内重复声明变量。
# ============================================================

$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path

# ① 载入全局参数与函数
. (Join-Path $here 'vars.ps1')

Write-Host "============================================================"
Write-Host "  Scaffold 启动"
Write-Host "  目标目录 : $targetDir"
Write-Host "  项目     : $projectName ($displayName)"
Write-Host "  Maven    : $groupId : $artifactId"
Write-Host "  包路径   : $packagePath"
Write-Host "============================================================"
Write-Host ""

# ② 依次执行各步骤
$steps = @('step1.ps1', 'step2.ps1', 'step3.ps1', 'step4.ps1', 'step5.ps1', 'step6.ps1')
foreach ($s in $steps) {
    $path = Join-Path $here $s
    if (-not (Test-Path $path)) {
        Write-Host "  ✗ 缺少步骤脚本: $s" ; exit 1
    }
    Write-Host "──[ $s ]────────────────────────────────────────────"
    . $path
    Write-Host ""
}

Write-Host "============================================================"
Write-Host "  Scaffold 全部步骤执行完毕"
Write-Host "============================================================"
