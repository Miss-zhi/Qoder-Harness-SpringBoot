/*
 * Copyright (c) 2026-07-21 Qoder. All rights reserved.
 */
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