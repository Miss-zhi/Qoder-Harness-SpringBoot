# 工作流 4：生成前端基础设施

## 目标
创建前端 4 层架构的完整基础设施：package.json / vite / tsconfig / HTML / React 入口 / 路由布局 / http 封装 / Dashboard 起始页。

## 输入变量
`targetDir`, `projectName`, `displayName`, `artifactId`, `port`, `webPort`, `year`, `date`

## 产出物（8 个文件）

| 文件 | 路径 | 说明 |
|------|------|------|
| package.json | `web/package.json` | npm 依赖 |
| vite.config.ts | `web/vite.config.ts` | Vite + 代理配置 |
| tsconfig.json | `web/tsconfig.json` | TypeScript 编译配置 |
| index.html | `web/index.html` | 入口页面 |
| main.tsx | `web/src/app/main.tsx` | React 入口 |
| App.tsx | `web/src/app/App.tsx` | 路由 + 左侧菜单 |
| http.ts | `web/src/infra/http.ts` | axios 封装 |
| DashboardPage.tsx | `web/src/ui/pages/DashboardPage.tsx` | Mock 起始页 |

## 验证方法
```powershell
Get-ChildItem "$targetDir\web" -Recurse -File | Select-Object FullName, Length
```
确认 8 个文件都存在且非空。
