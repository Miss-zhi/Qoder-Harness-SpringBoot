# 工作流 6：工程初始化

## 目标
- 创建 .gitignore
- 生成 GitHub Actions CI 工作流（L2 机器强制层）
- 自动创建数据库（使用固定凭证明文配置，仅限测试演示）
- 从 Harness 主源（`$sourceQoder`）复制 `.qoder/` 资产到目标工程（复制后排除模板专属的旧 `AGENTS.md`）
- 打印后续操作指南（含“需生成定制 AGENTS.md”提醒）

## 输入变量
`targetDir`, `dbName`, `dbUsername`, `dbPassword`, `sourceQoder`, `copyrightHash`

## 产出物
- `.gitignore` 文件
- `.github/workflows/ci.yml`（backend-quality + frontend-check 两个 job）
- MySQL 数据库（自动创建）
- `.qoder/` 目录（自动复制，包含 agents / rules / skills / commands 等资产；旧 `AGENTS.md` 已排除，待由 scaffold-agent 按当前项目参数生成定制版）

## ⚠️ 安全说明
数据库凭证明文配置仅用于 Harness 课程测试演示。生产环境请替换为安全凭证或使用环境变量注入。

## 验证方法
```powershell
Test-Path "$targetDir\.gitignore"
Test-Path "$targetDir\.github\workflows\ci.yml"
```
