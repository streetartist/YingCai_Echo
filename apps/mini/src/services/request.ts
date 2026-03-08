import Taro from '@tarojs/taro'
import type { ApiResponse } from '@yingcai/shared-types'

const BASE_URL = process.env.TARO_APP_API_BASE_URL ?? 'https://your-domain.com/api/v1'

const ACCESS_TOKEN_KEY = 'yc_access_token'
const REFRESH_TOKEN_KEY = 'yc_refresh_token'

let isRefreshing = false
let refreshQueue: Array<(token: string) => void> = []

async function refreshAccessToken(): Promise<string | null> {
  const refreshToken = Taro.getStorageSync(REFRESH_TOKEN_KEY)
  if (!refreshToken) return null

  try {
    const res = await Taro.request<ApiResponse<{ accessToken: string; refreshToken: string }>>({
      url: `${BASE_URL}/auth/refresh`,
      method: 'POST',
      data: { refreshToken },
    })

    if (res.data.code === 0) {
      const { accessToken, refreshToken: newRefresh } = res.data.data
      Taro.setStorageSync(ACCESS_TOKEN_KEY, accessToken)
      Taro.setStorageSync(REFRESH_TOKEN_KEY, newRefresh)
      return accessToken
    }
  } catch {
    // refresh 失败
  }

  // refresh 失败，清除 token 并跳转登录
  Taro.removeStorageSync(ACCESS_TOKEN_KEY)
  Taro.removeStorageSync(REFRESH_TOKEN_KEY)
  Taro.redirectTo({ url: '/pages/login/index' })
  return null
}

interface RequestOptions {
  url: string
  method?: 'GET' | 'POST' | 'PUT' | 'PATCH' | 'DELETE'
  data?: unknown
  skipAuth?: boolean
}

export async function request<T = unknown>(options: RequestOptions): Promise<T> {
  const { url, method = 'GET', data, skipAuth = false } = options

  const headers: Record<string, string> = {}
  if (data !== undefined && data !== null) {
    headers['Content-Type'] = 'application/json'
  }

  if (!skipAuth) {
    const token = Taro.getStorageSync(ACCESS_TOKEN_KEY)
    if (token) headers['Authorization'] = `Bearer ${token}`
  }

  const fullUrl = url.startsWith('http') ? url : `${BASE_URL}${url}`

  const res = await Taro.request<ApiResponse<T>>({
    url: fullUrl,
    method,
    data,
    header: headers,
  })

  // Token 过期，尝试刷新
  if (res.statusCode === 401 && !skipAuth) {
    if (isRefreshing) {
      // 等待刷新完成
      return new Promise((resolve, reject) => {
        refreshQueue.push(async (token) => {
          try {
            const retryRes = await Taro.request<ApiResponse<T>>({
              url: fullUrl,
              method,
              data,
              header: { ...headers, Authorization: `Bearer ${token}` },
            })
            resolve(retryRes.data.data)
          } catch (e) {
            reject(e)
          }
        })
      })
    }

    isRefreshing = true
    const newToken = await refreshAccessToken()
    isRefreshing = false

    if (newToken) {
      // 执行队列中的请求
      refreshQueue.forEach((cb) => cb(newToken))
      refreshQueue = []

      // 重试当前请求
      const retryRes = await Taro.request<ApiResponse<T>>({
        url: fullUrl,
        method,
        data,
        header: { ...headers, Authorization: `Bearer ${newToken}` },
      })
      return retryRes.data.data
    }

    throw new Error('登录已过期，请重新登录')
  }

  if (res.data.code !== 0) {
    const msg = res.data.message ?? '请求失败'
    Taro.showToast({ title: msg, icon: 'error', duration: 2000 })
    throw new Error(msg)
  }

  return res.data.data
}

// ─── 便捷方法 ────────────────────────────────────────────────

export const http = {
  get: <T>(url: string, data?: Record<string, unknown>) =>
    request<T>({ url, method: 'GET', data }),

  post: <T>(url: string, data?: unknown) =>
    request<T>({ url, method: 'POST', data }),

  patch: <T>(url: string, data?: unknown) =>
    request<T>({ url, method: 'PATCH', data }),

  delete: <T>(url: string) =>
    request<T>({ url, method: 'DELETE' }),
}
