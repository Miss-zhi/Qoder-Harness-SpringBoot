# ============================================================
# Step 4：生成前端基础设施
# 变量来源：run.ps1 已 dot-source vars.ps1
# ============================================================

$pn = $projectName
$d = $displayName
$a = $artifactId
$p = $port
$wp = $webPort

# 版权头（来自 vars.ps1，单一日期）
$crJs = $copyrightJava
$crHtml = $copyrightHtml

# ====== 1. package.json ======
$content = @"
{
  "name": "${a}-web",
  "private": true,
  "version": "1.0.0",
  "type": "module",
  "scripts": {
    "dev": "vite",
    "build": "tsc && vite build",
    "preview": "vite preview"
  },
  "dependencies": {
    "react": "^18.2.0",
    "react-dom": "^18.2.0",
    "react-router-dom": "^6.20.0",
    "antd": "^5.12.0",
    "@ant-design/icons": "^5.2.6",
    "axios": "^1.6.0"
  },
  "devDependencies": {
    "@types/react": "^18.2.0",
    "@types/react-dom": "^18.2.0",
    "@vitejs/plugin-react": "^4.2.0",
    "typescript": "^5.3.0",
    "vite": "^5.0.0"
  }
}
"@
Write-Utf8 -Path "$targetDir\web\package.json" -Content $content
Write-Host "  ✓ package.json"

# ====== 2. vite.config.ts ======
$content = @"
${crJs}
import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';

export default defineConfig({
  plugins: [react()],
  server: {
    port: ${wp},
    proxy: {
      '/api': {
        target: 'http://localhost:${p}',
        changeOrigin: true,
      },
    },
  },
});
"@
Write-Utf8 -Path "$targetDir\web\vite.config.ts" -Content $content
Write-Host "  ✓ vite.config.ts"

# ====== 3. tsconfig.json ======
$content = @"
{
  "compilerOptions": {
    "target": "ES2020",
    "useDefineForClassFields": true,
    "lib": ["ES2020", "DOM", "DOM.Iterable"],
    "module": "ESNext",
    "skipLibCheck": true,
    "moduleResolution": "bundler",
    "allowImportingTsExtensions": true,
    "resolveJsonModule": true,
    "isolatedModules": true,
    "noEmit": true,
    "jsx": "react-jsx",
    "strict": true,
    "noUnusedLocals": false,
    "noUnusedParameters": false,
    "noFallthroughCasesInSwitch": true
  },
  "include": ["src"]
}
"@
Write-Utf8 -Path "$targetDir\web\tsconfig.json" -Content $content
Write-Host "  ✓ tsconfig.json"

# ====== 4. index.html ======
$content = @"
${crHtml}
<!DOCTYPE html>
<html lang="zh-CN">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>${d}</title>
</head>
<body>
  <div id="root"></div>
  <script type="module" src="/src/app/main.tsx"></script>
</body>
</html>
"@
Write-Utf8 -Path "$targetDir\web\index.html" -Content $content
Write-Host "  ✓ index.html"

# ====== 5. main.tsx ======
$content = @"
${crJs}
import React from 'react';
import ReactDOM from 'react-dom/client';
import { BrowserRouter } from 'react-router-dom';
import { ConfigProvider } from 'antd';
import zhCN from 'antd/locale/zh_CN';
import App from './App';

ReactDOM.createRoot(document.getElementById('root')!).render(
  <React.StrictMode>
    <ConfigProvider locale={zhCN}>
      <BrowserRouter>
        <App />
      </BrowserRouter>
    </ConfigProvider>
  </React.StrictMode>
);
"@
Write-Utf8 -Path "$targetDir\web\src\app\main.tsx" -Content $content
Write-Host "  ✓ main.tsx"

# ====== 6. App.tsx ======
$content = @"
${crJs}
import React from 'react';
import { Routes, Route, Navigate } from 'react-router-dom';
import { Layout, Menu } from 'antd';
import { useNavigate, useLocation } from 'react-router-dom';
import { DashboardOutlined } from '@ant-design/icons';
import DashboardPage from '../ui/pages/DashboardPage';

const { Header, Sider, Content } = Layout;

const menuItems = [
  { key: '/', icon: <DashboardOutlined />, label: '仪表盘' },
];

const App: React.FC = () => {
  const navigate = useNavigate();
  const location = useLocation();

  return (
    <Layout style={{ minHeight: '100vh' }}>
      <Sider width={200} theme="dark">
        <div style={{ height: 64, display: 'flex', alignItems: 'center', justifyContent: 'center', color: '#fff', fontSize: 16, fontWeight: 'bold' }}>
          ${d}
        </div>
        <Menu
          theme="dark"
          mode="inline"
          selectedKeys={[location.pathname]}
          items={menuItems}
          onClick={({ key }) => navigate(key)}
        />
      </Sider>
      <Layout>
        <Header style={{ background: '#fff', padding: '0 24px', fontSize: 16, fontWeight: 500, borderBottom: '1px solid #f0f0f0', display: 'flex', alignItems: 'center' }}>
          {menuItems.find((item) => item.key === location.pathname)?.label || '仪表盘'}
        </Header>
        <Content style={{ padding: 24, background: '#f5f5f5' }}>
          <Routes>
            <Route path="/" element={<DashboardPage />} />
            <Route path="*" element={<Navigate to="/" replace />} />
          </Routes>
        </Content>
      </Layout>
    </Layout>
  );
};

export default App;
"@
Write-Utf8 -Path "$targetDir\web\src\app\App.tsx" -Content $content
Write-Host "  ✓ App.tsx"

# ====== 7. http.ts ======
$content = @"
${crJs}
import axios from 'axios';

const http = axios.create({ baseURL: '/api' });

http.interceptors.response.use(
  response => {
    const body = response.data;
    if (body && typeof body === 'object' && 'code' in body) {
      if (body.code === 200) {
        response.data = body.data;
      } else {
        console.error('API Error:', body.message);
        return Promise.reject(new Error(body.message || '请求失败'));
      }
    }
    return response;
  },
  error => {
    console.error('API Error:', error);
    return Promise.reject(error);
  }
);

export default http;
"@
Write-Utf8 -Path "$targetDir\web\src\infra\http.ts" -Content $content
Write-Host "  ✓ http.ts"

# ====== 8. DashboardPage.tsx ======
$content = @"
${crJs}
import React, { useEffect, useState, useCallback } from 'react';
import { Table, Button, Space, Form, Input, Select, message, Popconfirm, Card, Tag, Row, Col } from 'antd';
import type { TablePaginationConfig } from 'antd';
import { PlusOutlined, SearchOutlined, ReloadOutlined, DeleteOutlined } from '@ant-design/icons';

interface DashboardItem {
  id: number;
  name: string;
  category: string;
  status: string;
  createdAt: string;
}

const mockData: DashboardItem[] = [
  { id: 1, name: '示例项目 A', category: '开发', status: 'active', createdAt: '2026-06-01' },
  { id: 2, name: '示例项目 B', category: '测试', status: 'active', createdAt: '2026-06-05' },
  { id: 3, name: '示例项目 C', category: '运维', status: 'inactive', createdAt: '2026-06-10' },
  { id: 4, name: '示例项目 D', category: '开发', status: 'active', createdAt: '2026-06-15' },
  { id: 5, name: '示例项目 E', category: '设计', status: 'inactive', createdAt: '2026-06-20' },
];

const DashboardPage: React.FC = () => {
  const [data, setData] = useState<DashboardItem[]>([]);
  const [loading, setLoading] = useState(false);
  const [selectedRowKeys, setSelectedRowKeys] = useState<React.Key[]>([]);
  const [pagination, setPagination] = useState({ current: 1, pageSize: 10, total: 0 });
  const [queryForm] = Form.useForm();

  const loadData = useCallback(async () => {
    setLoading(true);
    try {
      await new Promise((resolve) => setTimeout(resolve, 300));
      setData(mockData);
      setPagination((prev) => ({ ...prev, total: mockData.length }));
    } catch {
      message.error('加载失败');
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => { loadData(); }, [loadData]);

  const handleSearch = () => { loadData(); };
  const handleReset = () => { queryForm.resetFields(); loadData(); };
  const handleDelete = (id: number) => { message.success('删除成功'); loadData(); };
  const handleBatchDelete = () => {
    if (selectedRowKeys.length === 0) { message.warning('请先选择数据'); return; }
    message.success('批量删除成功');
    setSelectedRowKeys([]);
    loadData();
  };
  const handleTableChange = (pag: TablePaginationConfig) => {
    setPagination((prev) => ({ ...prev, current: pag.current ?? 1, pageSize: pag.pageSize ?? 10 }));
  };

  const columns = [
    { title: 'ID', dataIndex: 'id', key: 'id', width: 80 },
    { title: '名称', dataIndex: 'name', key: 'name' },
    { title: '分类', dataIndex: 'category', key: 'category', width: 100 },
    { title: '状态', dataIndex: 'status', key: 'status', width: 100,
      render: (s: string) => s === 'active' ? <Tag color="green">启用</Tag> : <Tag color="default">停用</Tag> },
    { title: '创建时间', dataIndex: 'createdAt', key: 'createdAt', width: 120 },
    { title: '操作', key: 'action', width: 120,
      render: (_: unknown, r: DashboardItem) => (
        <Space>
          <Button size="small" type="link">编辑</Button>
          <Popconfirm title="确认删除?" onConfirm={() => handleDelete(r.id)}>
            <Button size="small" type="link" danger>删除</Button>
          </Popconfirm>
        </Space>
      ) },
  ];

  return (
    <div>
      <Card size="small" style={{ marginBottom: 16 }}>
        <Form form={queryForm} layout="inline">
          <Form.Item name="name" label="名称"><Input placeholder="请输入" allowClear /></Form.Item>
          <Form.Item name="category" label="分类">
            <Select placeholder="请选择" allowClear style={{ width: 120 }}>
              <Select.Option value="开发">开发</Select.Option>
              <Select.Option value="测试">测试</Select.Option>
              <Select.Option value="运维">运维</Select.Option>
            </Select>
          </Form.Item>
          <Form.Item>
            <Space>
              <Button type="primary" icon={<SearchOutlined />} onClick={handleSearch}>查询</Button>
              <Button icon={<ReloadOutlined />} onClick={handleReset}>重置</Button>
            </Space>
          </Form.Item>
        </Form>
      </Card>
      <Row justify="space-between" style={{ marginBottom: 12 }}>
        <Col>
          <Space>
            <Button type="primary" icon={<PlusOutlined />}>新增</Button>
            <Button danger icon={<DeleteOutlined />} onClick={handleBatchDelete}>批量删除</Button>
          </Space>
        </Col>
      </Row>
      <Table dataSource={data} columns={columns} rowKey="id" loading={loading}
        rowSelection={{ selectedRowKeys, onChange: (k) => setSelectedRowKeys(k) }}
        pagination={{ current: pagination.current, pageSize: pagination.pageSize, total: pagination.total,
          showSizeChanger: true, showQuickJumper: true,
          showTotal: (t) => '共 ' + t + ' 条' }}
        onChange={handleTableChange} />
    </div>
  );
};

export default DashboardPage;
"@
Write-Utf8 -Path "$targetDir\web\src\ui\pages\DashboardPage.tsx" -Content $content
Write-Host "  ✓ DashboardPage.tsx"

Write-Host ""
Write-Host "前端基础设施生成完成，共 8 个文件"

