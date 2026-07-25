# ============================================================
# Step 6：工程初始化（.gitignore / CI / 数据库 / .qoder 资产）
# 变量来源：run.ps1 已 dot-source vars.ps1（$targetDir/$sourceQoder 等）
# ============================================================

$db = $dbName
$du = $dbUsername
$dp = $dbPassword

# ====== .gitignore ======
$content = @"
# Dependencies
web/node_modules/

# Build output
**/target/
web/dist/

# IDE
.vscode/
.idea/

# OS
.DS_Store
Thumbs.db
"@
Write-Utf8 -Path "$targetDir\.gitignore" -Content $content
Write-Host "  ✓ .gitignore"

# ====== CI 工作流（L2 机器强制层）======
# 说明：单引号 here-string 避免 PowerShell 解析 YAML 中的 $；
#       __CR__ 占位符替换为版权头（vars.ps1 派生）。
$ci = @'
__CR__
# Harness Engineering — CI 质量门
#
# backend-quality：Checkstyle + ArchUnit + JaCoCo（报告 + 行覆盖率 ≥85% 硬门禁）+ 集成测试（MySQL service）
# frontend-check ：TypeScript 类型检查 + 构建
#
# 放置位置：.github/workflows/ci.yml

name: CI

on:
  push:
    branches: [main, develop]
  pull_request:
    branches: [main]

jobs:
  backend-quality:
    runs-on: ubuntu-latest
    services:
      mysql:
        image: mysql:8.0
        env:
          MYSQL_ROOT_PASSWORD: ci_password
          MYSQL_DATABASE: __DB__
        ports:
          - 3306:3306
        options: >-
          --health-cmd="mysqladmin ping -h localhost"
          --health-interval=10s
          --health-timeout=5s
          --health-retries=5
    defaults:
      run:
        working-directory: backend
    env:
      DB_URL: jdbc:mysql://localhost:3306/__DB__?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC
      DB_USERNAME: root
      DB_PASSWORD: ci_password
    steps:
      - uses: actions/checkout@v4

      - name: Set up JDK 17
        uses: actions/setup-java@v4
        with:
          distribution: temurin
          java-version: "17"
          cache: maven

      # 一条命令跑全部检查：compile -> test（含 ArchUnit 分层/质量测试 + 集成测试）
      # -> checkstyle（绑定 verify）-> jacoco 覆盖率聚合检查
      - name: Build & Verify
        run: mvn -B clean verify

      - name: Upload Coverage Report
        uses: actions/upload-artifact@v4
        if: always()
        with:
          name: jacoco-report
          path: backend/**/target/site/jacoco/

  frontend-check:
    runs-on: ubuntu-latest
    defaults:
      run:
        working-directory: web
    steps:
      - uses: actions/checkout@v4

      - uses: actions/setup-node@v4
        with:
          node-version: "20"

      - name: Install dependencies
        run: npm install

      - name: TypeScript Check
        run: npx tsc --noEmit

      - name: Frontend Build
        run: npm run build
'@
$ci = $ci.Replace('__CR__', $copyrightHash).Replace('__DB__', $dbName)
Write-Utf8 -Path "$targetDir\.github\workflows\ci.yml" -Content $ci
Write-Host "  ✓ .github/workflows/ci.yml（含 MySQL service + DB env）"

# ====== 创建数据库 ======
Write-Host ""
Write-Host "【数据库】创建数据库 $db ..."
$mysql = "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe"
$createSql = "CREATE DATABASE IF NOT EXISTS $db DEFAULT CHARSET utf8mb4"

try {
    & $mysql -h localhost -u $du -p$dp -e $createSql 2>&1 | Out-Null
    Write-Host "  ✓ 数据库 $db 已存在或创建成功"
} catch {
    Write-Host "  ⚠ 自动创建失败，请手动执行："
    Write-Host "  mysql -u root -p -e `"CREATE DATABASE IF NOT EXISTS $db DEFAULT CHARSET utf8mb4;`""
}

# ====== 复制开发指南 ======
$guideSrc = Join-Path (Split-Path $sourceQoder -Parent) 'Harness-Engineering-开发指南.md'
if (Test-Path $guideSrc) {
    $guideContent = Get-Content $guideSrc -Raw -Encoding UTF8
    # 替换指南中的基线包名引用
    $guideContent = $guideContent -replace 'com\.scaffold', $groupId
    $guideContent = $guideContent -replace 'com/scaffold', ($groupId -replace '\\.', '/')
    $guideContent = $guideContent -replace 'scaffold-', ($a + '-')
    Write-Utf8 -Path "$targetDir\Harness-Engineering-开发指南.md" -Content $guideContent
    Write-Host "  ✓ Harness-Engineering-开发指南.md"
} else {
    Write-Host "  ⚠ 开发指南不存在: $guideSrc"
}

# ====== 复制 .qoder 资产 ======
$targetQoder = "$targetDir\.qoder"
Write-Host ""
Write-Host "【Qoder 资产】复制 .qoder 目录到目标工程..."
if (Test-Path $sourceQoder) {
    Copy-Item -Recurse -Force $sourceQoder $targetQoder
    # 排除旧 AGENTS.md：主源里的 AGENTS.md 是模板项目专属内容（项目名/业务模块硬编码），
    # 不适用于新工程；删除后由 scaffold-agent 按当前项目参数生成定制版本。
    $oldAgents = "$targetQoder\AGENTS.md"
    if (Test-Path $oldAgents) {
        Remove-Item -Force $oldAgents
        Write-Host "  ✓ 已排除旧 AGENTS.md（待按当前项目生成定制版本）"
    }
    # 替换 .mdc 规则文件中的基线包名（com.harness → 当前项目 groupId）
    $mdcFiles = Get-ChildItem -Recurse -Path "$targetQoder\rules" -Filter "*.mdc" -ErrorAction SilentlyContinue
    if ($mdcFiles) {
        $slashPkg = $groupId -replace '\\.', '/'
        foreach ($f in $mdcFiles) {
            $text = Get-Content $f.FullName -Raw -Encoding UTF8
            $text = $text -replace 'com\\.harness', $groupId
            $text = $text -replace 'com/harness', $slashPkg
            [System.IO.File]::WriteAllText($f.FullName, $text, [System.Text.UTF8Encoding]::new($false))
        }
        Write-Host "  ✓ .mdc 规则文件包名已替换为 $groupId"
    }
    Write-Host "  ✓ .qoder 目录已复制（含 rules / agents / skills / commands）"
} else {
    Write-Host "  ⚠ 源 .qoder 目录不存在: $sourceQoder"
}

Write-Host ""
Write-Host "============================================"
Write-Host "  脚手架搭建完成！"
Write-Host "  工程路径: $targetDir"
Write-Host "============================================"
Write-Host ""
Write-Host "后续操作："
Write-Host ""
Write-Host "【数据库】创建完毕"
Write-Host "  数据库名: $db"
Write-Host "  用户名: $du / 密码: $dp"
Write-Host ""
Write-Host "【.qoder 资产】已自动复制到目标工程"
Write-Host "  可直接使用 develop-agent 添加业务模块"
Write-Host ""
Write-Host "【AI 配置】旧 AGENTS.md 已排除，需生成定制版本："
Write-Host "  请由 scaffold-agent 按当前项目参数（项目名/包名/模块结构）"
Write-Host "  生成 $targetDir\.qoder\AGENTS.md"
Write-Host ""
Write-Host "【质量门】机器强制层验证："
Write-Host "  cd $targetDir\backend"
Write-Host "  mvn -B clean verify              # Checkstyle + ArchUnit + JaCoCo 一次跑完"
Write-Host ""
Write-Host "【后端】编译验证："
Write-Host "  cd $targetDir\backend"
Write-Host "  mvn compile -pl api -am"
Write-Host ""
Write-Host "【后端】安装本地依赖（首次运行需要）："
Write-Host "  cd $targetDir\backend"
Write-Host "  mvn install -pl framework,domain,business -am -DskipTests"
Write-Host ""
Write-Host "【后端】启动："
Write-Host "  cd $targetDir\backend"
Write-Host "  mvn spring-boot:run -pl api"
Write-Host ""
Write-Host "【前端】安装依赖："
Write-Host "  cd $targetDir\web"
Write-Host "  npm install"
Write-Host ""
Write-Host "【前端】启动："
Write-Host "  cd $targetDir\web"
Write-Host "  npm run dev"
Write-Host ""
Write-Host "--------------------------------------------"
Write-Host "如需添加业务模块，使用以下 Agent："
Write-Host "  /develop-agent → 在已有工程中新增 CRUD 模块"
Write-Host "============================================"
