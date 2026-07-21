/*
 * Copyright (c) 2026-07-21 Qoder. All rights reserved.
 */
package com.scaffold.domain.common;

import java.util.List;

public class PageResult<T> {

    private List<T> list;
    private long total;
    private int pageNo;
    private int pageSize;

    public PageResult() {}
    public PageResult(List<T> list, long total, int pageNo, int pageSize) {
        this.list = list; this.total = total; this.pageNo = pageNo; this.pageSize = pageSize;
    }

    public List<T> getList() { return list; }
    public void setList(List<T> list) { this.list = list; }
    public long getTotal() { return total; }
    public void setTotal(long total) { this.total = total; }
    public int getPageNo() { return pageNo; }
    public void setPageNo(int pageNo) { this.pageNo = pageNo; }
    public int getPageSize() { return pageSize; }
    public void setPageSize(int pageSize) { this.pageSize = pageSize; }
    public int getTotalPages() { return pageSize == 0 ? 0 : (int) Math.ceil((double) total / pageSize); }
}