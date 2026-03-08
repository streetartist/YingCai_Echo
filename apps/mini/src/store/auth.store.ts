import { create } from 'zustand'
import Taro from '@tarojs/taro'
import type { ApprovalStatus, Role } from '@yingcai/shared-types'

const ACCESS_TOKEN_KEY = 'yc_access_token'
const REFRESH_TOKEN_KEY = 'yc_refresh_token'
const USER_INFO_KEY = 'yc_user_info'

interface AuthState {
  accessToken: string | null
  refreshToken: string | null
  userId: number | null
  role: Role | null
  approvalStatus: ApprovalStatus | null
  isLoggedIn: boolean

  loadTokens: () => void
  setTokens: (access: string, refresh: string) => void
  setUserInfo: (userId: number, role: Role, approvalStatus: ApprovalStatus) => void
  logout: () => void
}

export const useAuthStore = create<AuthState>((set) => ({
  accessToken: null,
  refreshToken: null,
  userId: null,
  role: null,
  approvalStatus: null,
  isLoggedIn: false,

  loadTokens: () => {
    const access = Taro.getStorageSync(ACCESS_TOKEN_KEY)
    const refresh = Taro.getStorageSync(REFRESH_TOKEN_KEY)
    const userInfo = Taro.getStorageSync(USER_INFO_KEY)
    if (access && refresh) {
      set({
        accessToken: access,
        refreshToken: refresh,
        isLoggedIn: true,
        ...(userInfo ? JSON.parse(userInfo) : {}),
      })
    }
  },

  setTokens: (access, refresh) => {
    Taro.setStorageSync(ACCESS_TOKEN_KEY, access)
    Taro.setStorageSync(REFRESH_TOKEN_KEY, refresh)
    set({ accessToken: access, refreshToken: refresh, isLoggedIn: true })
  },

  setUserInfo: (userId, role, approvalStatus) => {
    Taro.setStorageSync(USER_INFO_KEY, JSON.stringify({ userId, role, approvalStatus }))
    set({ userId, role, approvalStatus })
  },

  logout: () => {
    Taro.removeStorageSync(ACCESS_TOKEN_KEY)
    Taro.removeStorageSync(REFRESH_TOKEN_KEY)
    Taro.removeStorageSync(USER_INFO_KEY)
    set({
      accessToken: null,
      refreshToken: null,
      userId: null,
      role: null,
      approvalStatus: null,
      isLoggedIn: false,
    })
  },
}))
