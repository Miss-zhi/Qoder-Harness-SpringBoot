---
name: Start All
description: 同时启动后端服务和前端开发服务器
---
同时启动前后端服务：

1. 启动后端：`cd backend && mvn install -D"maven.test.skip=true" -q && cd api && mvn spring-boot:run`
2. 启动前端：`cd web && npm run dev`

使用 PowerShell 的 `Start-Process` 在后台并行启动两个服务。
