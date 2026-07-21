# ============================================================
# Scaffold Agent - 全局参数模板（单一数据源）
# ============================================================
# Agent 使用方式：
#   1. 读取本文件，将下方【① 项目参数】的 __TOKEN__ 替换为用户输入
#   2. 写入 $targetDir\.scaffold\vars.ps1
#   3. 连同 run.ps1 + 各 workflow 的 script.ps1（重命名为 step1..6.ps1）
#      一并复制到 $targetDir\.scaffold\，最后执行 run.ps1
#
# 说明：② 派生变量 / ③ 公共函数无需改动，改新项目只动【① 项目参数】。
# ============================================================

# ------------------------------------------------------------
# ① 项目参数（Agent 用用户输入替换 __TOKEN__）
# ------------------------------------------------------------
$script:targetDir    = '__TARGET_DIR__'     # 生成目标根目录，如 D:\DEV\CODE\Crm
$script:projectName  = '__PROJECT_NAME__'   # Spring Boot 启动类前缀（PascalCase），如 Crm
$script:displayName  = '__DISPLAY_NAME__'   # 展示名（中文/任意），如 客户管理
$script:groupId      = '__GROUP__'          # Maven groupId / Java 基础包，如 com.crm
$script:artifactId   = '__ARTIFACT__'       # Maven artifactId 前缀（小写），如 crm

# 数据库
$script:dbName       = '__DB_NAME__'        # 如 crm_db（默认从 projectName 推导 snake_case）
$script:dbUsername   = '__DB_USERNAME__'    # 测试演示固定为 ry
$script:dbPassword   = '__DB_PASSWORD__'    # 测试演示固定为 password

# 端口
$script:port         = '__PORT__'           # 后端端口，默认 8080
$script:webPort      = '__WEB_PORT__'       # 前端端口，默认 3000

# 版权日期（格式 yyyy-MM-dd，与 copyright-header 规范一致）
$script:date         = '__DATE__'           # 如 2026-07-20

# .qoder 资产主源目录（step6 复制来源）
$script:sourceQoder  = '__SOURCE_QODER__'   # 如 d:\桌面\harness-master\.qoder

# 质量工具链版本（L2 机器强制层 / L4 覆盖率）
$script:archunitVersion       = '1.3.0'
$script:checkstyleVersion     = '10.12.4'
$script:checkstylePluginVer   = '3.3.1'
$script:jacocoVersion         = '0.8.11'

# ------------------------------------------------------------
# ② 派生变量（自动计算，勿手改）
# ------------------------------------------------------------
# 包路径（Java 目录格式）：com.crm -> com\crm
$script:packagePath  = $groupId.Replace('.', '\')
# 版权头文本（单一日期，符合 copyright-header.mdc）
$script:copyrightJava = "/*`n * Copyright (c) $date Qoder. All rights reserved.`n */"
$script:copyrightHtml = "<!--`n  Copyright (c) $date Qoder. All rights reserved.`n-->"
$script:copyrightHash = "# Copyright (c) $date Qoder. All rights reserved."

# ------------------------------------------------------------
# ③ 公共函数
# ------------------------------------------------------------
# 以 UTF-8【无 BOM】写文件。
# 根因：Windows PowerShell 5.1 的 `Out-File -Encoding utf8` 会写入
#       BOM，导致 javac 报 "非法字符 '\ufeff'"。此函数彻底规避。
function Write-Utf8 {
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [Parameter(Mandatory = $true)][string]$Content
    )
    $dir = Split-Path -Parent $Path
    if ($dir -and -not (Test-Path $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
    }
    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($Path, $Content, $utf8NoBom)
}
