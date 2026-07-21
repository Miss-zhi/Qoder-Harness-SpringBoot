/*
 * Copyright (c) 2026-07-21 Qoder. All rights reserved.
 */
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