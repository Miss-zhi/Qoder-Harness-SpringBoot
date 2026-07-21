/*
 * Copyright (c) 2026-07-21 Qoder. All rights reserved.
 */
package com.scaffold.framework;

public class Result<T> {

    private static final int CODE_SUCCESS = 200;
    private static final int CODE_ERROR = 500;

    private int code;
    private String message;
    private T data;

    private Result() {}
    private Result(int code, String message, T data) {
        this.code = code; this.message = message; this.data = data;
    }

    public static <T> Result<T> success(T data) { return new Result<>(CODE_SUCCESS, "success", data); }
    public static <T> Result<T> success() { return new Result<>(CODE_SUCCESS, "success", null); }
    public static <T> Result<T> error(int code, String message) { return new Result<>(code, message, null); }
    public static <T> Result<T> error(String message) { return new Result<>(CODE_ERROR, message, null); }

    public int getCode() { return code; }
    public String getMessage() { return message; }
    public T getData() { return data; }
}