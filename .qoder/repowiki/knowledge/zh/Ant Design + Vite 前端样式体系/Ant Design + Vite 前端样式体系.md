---
kind: frontend_style
name: Ant Design + Vite 前端样式体系
category: frontend_style
scope:
    - '**'
source_files:
    - web/package.json
    - web/vite.config.ts
    - web/src/app/App.tsx
    - web/src/ui/pages/DashboardPage.tsx
    - web/tsconfig.json
---

该仓库的前端样式体系基于 **React + Vite + Ant Design** 构建，采用组件库原生主题与内联样式为主，未引入独立的 CSS/SCSS/Less 文件、CSS-in-JS 或 Tailwind 等样式方案。

### 1. 使用的系统与工具
- **UI 框架**：Ant Design v5（`antd`）及其图标库 `@ant-design/icons`
- **构建工具**：Vite 5 + `@vitejs/plugin-react`
- **路由**：react-router-dom v6
- **HTTP 客户端**：axios（封装于 `src/infra/http.ts`）
- **语言**：TypeScript（strict 模式，jsx: react-jsx）

### 2. 核心文件与位置
- `web/package.json`：声明 antd、@ant-design/icons、react-router-dom、axios 等依赖
- `web/vite.config.ts`：Vite 配置，包含开发代理 `/api → http://localhost:8080`
- `web/src/app/App.tsx`：应用根布局，使用 Ant Design 的 `Layout`、`Menu`、`Header`、`Content` 搭建侧边栏+顶栏+内容区的后台管理布局
- `web/src/ui/pages/DashboardPage.tsx`：仪表盘页面，使用 Ant Design 的 `Table`、`Form`、`Card`、`Button`、`Space`、`Tag`、`Popconfirm` 等组件
- `web/tsconfig.json`：TypeScript 编译选项，启用 strict 模式、ESNext module、react-jsx

### 3. 架构与约定
- **无全局样式文件**：未发现任何 `.css`、`.scss`、`.less` 文件或 CSS 变量定义，所有视觉样式通过 Ant Design 组件属性与 React 内联 `style={{}}` 实现
- **主题策略**：直接使用 Ant Design 默认主题，通过组件 `theme="dark"` 切换暗色侧边栏和菜单，未自定义主题 token
- **布局模式**：采用 Ant Design `Layout` 组件的标准后台管理布局（Sider 侧边栏 + Header 顶栏 + Content 内容区），固定宽度 200px 的 Sider
- **响应式**：未引入响应式媒体查询或移动端适配方案，布局为桌面端固定宽度
- **组件组织**：页面级组件放在 `src/ui/pages/`，通用组件预留 `src/ui/components/`（当前为空），服务层在 `src/service/`，基础设施在 `src/infra/`

### 4. 开发者应遵循的规则
- 优先使用 Ant Design 组件的原生 props 和 theme 属性进行样式控制，避免编写自定义 CSS
- 如需局部样式覆盖，使用 React 内联 `style` 属性，保持样式就近原则
- 不新增独立样式文件（.css/.scss/.less），除非项目演进需要引入样式工程化方案
- 颜色、间距等设计值应复用 Ant Design 内置 token（如 `#f5f5f5`、`#f0f0f0` 已在代码中出现）
- 页面结构遵循 Layout + Card + Table/Form 的后台管理页标准模式