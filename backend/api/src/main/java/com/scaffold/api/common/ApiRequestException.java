/*
 * Copyright (c) 2026-07-21 Qoder. All rights reserved.
 */
package com.scaffold.api.common;

public class ApiRequestException extends RuntimeException {

    private static final int CODE_BAD_REQUEST = 400;

    private final int code;

    public ApiRequestException(String message) {
        super(message);
        this.code = CODE_BAD_REQUEST;
    }

    public ApiRequestException(int code, String message) {
        super(message);
        this.code = code;
    }

    public int getCode() { return code; }
}