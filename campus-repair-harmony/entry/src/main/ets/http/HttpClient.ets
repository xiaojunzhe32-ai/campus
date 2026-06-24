import http from '@ohos.net.http';
import fs from '@ohos.file.fs';
import util from '@ohos.util';
import { ApiConfig } from './ApiConfig';
import { StorageUtil } from '../utils/Storage';
import { ApiResponse } from '../model/Response';

// HTTP客户端封装
export class HttpClient {
  private static instance: HttpClient;

  private constructor() {
  }

  static getInstance(): HttpClient {
    if (!HttpClient.instance) {
      HttpClient.instance = new HttpClient();
    }
    return HttpClient.instance;
  }

  // GET请求
  async get<T>(url: string, params?: Record<string, string | number>): Promise<ApiResponse<T>> {
    let fullUrl = ApiConfig.BASE_URL + url;
    if (params) {
      const entries = Object.entries(params);
      const parts: string[] = [];
      for (let i = 0; i < entries.length; i++) {
        const key = entries[i][0];
        const value = String(entries[i][1]);
        parts.push(key + '=' + encodeURIComponent(value));
      }
      fullUrl += '?' + parts.join('&');
    }

    return this.request<T>('GET', fullUrl);
  }

  // POST请求
  async post<T>(url: string, body?: object): Promise<ApiResponse<T>> {
    const fullUrl = ApiConfig.BASE_URL + url;
    return this.request<T>('POST', fullUrl, body);
  }

  // PUT请求
  async put<T>(url: string, body?: object): Promise<ApiResponse<T>> {
    const fullUrl = ApiConfig.BASE_URL + url;
    return this.request<T>('PUT', fullUrl, body);
  }

  // DELETE请求
  async delete<T>(url: string): Promise<ApiResponse<T>> {
    const fullUrl = ApiConfig.BASE_URL + url;
    return this.request<T>('DELETE', fullUrl);
  }

  // 上传文件 (使用 http 模块的 multipart 上传)
  async uploadFile(url: string, filePath: string): Promise<ApiResponse<string>> {
    const fullUrl = ApiConfig.BASE_URL + url;
    const httpRequest = http.createHttp();

    try {
      const token = await StorageUtil.getToken();

      // 根据文件扩展名判断contentType
      let contentType: string = 'image/jpeg';
      let extension: string = '.jpg';
      if (filePath.endsWith('.png')) {
        contentType = 'image/png';
        extension = '.png';
      } else if (filePath.endsWith('.gif')) {
        contentType = 'image/gif';
        extension = '.gif';
      } else if (filePath.endsWith('.webp')) {
        contentType = 'image/webp';
        extension = '.webp';
      }

      console.info('上传文件请求: url=' + fullUrl + ', filePath=' + filePath + ', contentType=' + contentType);

      // 构建 multipart 请求
      const boundary: string = '----WebKitFormBoundary' + Date.now();
      const multipartHeader: string =
        '--' + boundary + '\r\n' +
        'Content-Disposition: form-data; name="file"; filename="upload' + extension + '"\r\n' +
        'Content-Type: ' + contentType + '\r\n\r\n';

      const multipartFooter: string = '\r\n--' + boundary + '--\r\n';

      // 使用 TextEncoder 编码
      const encoder = new util.TextEncoder();
      const headerBuffer: Uint8Array = encoder.encodeInto(multipartHeader);
      const footerBuffer: Uint8Array = encoder.encodeInto(multipartFooter);

      // 打开文件读取内容
      const file = fs.openSync(filePath, fs.OpenMode.READ_ONLY);
      const fileStat: fs.Stat = fs.statSync(filePath);
      const fileSize: number = fileStat.size;
      console.info('文件大小: ' + fileSize);

      const fileBuffer: ArrayBuffer = new ArrayBuffer(fileSize);
      fs.readSync(file.fd, fileBuffer);
      fs.closeSync(file);

      const fileData: Uint8Array = new Uint8Array(fileBuffer);

      // 合并所有部分
      const totalSize: number = headerBuffer.length + fileSize + footerBuffer.length;
      const requestBody: Uint8Array = new Uint8Array(totalSize);

      let offset: number = 0;
      for (let i = 0; i < headerBuffer.length; i++) {
        requestBody[offset++] = headerBuffer[i];
      }
      for (let i = 0; i < fileData.length; i++) {
        requestBody[offset++] = fileData[i];
      }
      for (let i = 0; i < footerBuffer.length; i++) {
        requestBody[offset++] = footerBuffer[i];
      }

      console.info('请求体总大小: ' + totalSize);

      const options: http.HttpRequestOptions = {
        method: http.RequestMethod.POST,
        header: {
          'Content-Type': 'multipart/form-data; boundary=' + boundary,
          'Authorization': token ? 'Bearer ' + token : '',
          'Accept': 'application/json'
        },
        extraData: requestBody.buffer,
        expectDataType: http.HttpDataType.STRING,
        connectTimeout: 60000,
        readTimeout: 60000
      };

      const response = await httpRequest.request(fullUrl, options);
      console.info('上传响应: code=' + response.responseCode + ', result=' + response.result);

      if (response.responseCode === 200) {
        const result: ApiResponse<string> = JSON.parse(response.result as string) as ApiResponse<string>;
        return result;
      } else {
        return {
          code: response.responseCode,
          message: '上传失败: HTTP ' + response.responseCode,
          data: ''
        };
      }

    } catch (error) {
      const err: Error = error as Error;
      console.error('文件上传异常: ' + err.message);
      return {
        code: -1,
        message: '上传失败: ' + err.message,
        data: ''
      };
    } finally {
      httpRequest.destroy();
    }
  }

  // 通用请求方法 - 每次请求创建新的HttpRequest实例
  private async request<T>(method: string, url: string, body?: object): Promise<ApiResponse<T>> {
    const httpRequest = http.createHttp();
    try {
      const token = await StorageUtil.getToken();

      const headers: Record<string, string> = {
        'Content-Type': 'application/json',
        'Authorization': token ? 'Bearer ' + token : ''
      };

      const options: http.HttpRequestOptions = {
        method: method as http.RequestMethod,
        header: headers,
        extraData: body ? JSON.stringify(body) : undefined,
        expectDataType: http.HttpDataType.STRING,
        connectTimeout: 60000,
        readTimeout: 60000
      };

      const response = await httpRequest.request(url, options);

      if (response.responseCode === 200) {
        const result = JSON.parse(response.result as string) as ApiResponse<T>;
        return result;
      } else {
        const errResponse: ApiResponse<T> = {
          code: response.responseCode,
          message: '请求失败',
          data: null as T
        };
        return errResponse;
      }
    } catch (error) {
      console.error('HTTP请求错误:', error);
      const errResponse: ApiResponse<T> = {
        code: -1,
        message: '网络连接失败，请检查网络',
        data: null as T
      };
      return errResponse;
    } finally {
      httpRequest.destroy();
    }
  }
}

// 创建全局实例
export const httpClient = HttpClient.getInstance();