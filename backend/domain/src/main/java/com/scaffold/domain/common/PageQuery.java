/*
 * Copyright (c) 2026-07-21 Qoder. All rights reserved.
 */
package com.scaffold.domain.common;

public class PageQuery {

    private static final int DEFAULT_PAGE_SIZE = 20;

    private int pageNo = 1;
    private int pageSize = DEFAULT_PAGE_SIZE;

    public PageQuery() {}
    public PageQuery(int pageNo, int pageSize) {
        this.pageNo = pageNo;
        this.pageSize = pageSize;
    }

    public int getPageNo() { return pageNo; }
    public void setPageNo(int pageNo) { this.pageNo = pageNo; }
    public int getPageSize() { return pageSize; }
    public void setPageSize(int pageSize) { this.pageSize = pageSize; }
    public int getOffset() { return (pageNo - 1) * pageSize; }
}