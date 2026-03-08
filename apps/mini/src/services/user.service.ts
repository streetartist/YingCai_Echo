import { http } from './request'

export const userApi = {
  me: () =>
    http.get<{
      id: number
      nickname: string
      avatarUrl?: string
      role: string
      approvalStatus: string
      isActive: boolean
      createdAt: string
      profile: {
        bio?: string
        birthday?: string
        hometown?: string
        tags?: string[]
        major?: string
        studentId?: string
        realName?: string
        socialLinks?: Record<string, string>
        timeline?: Array<{ title: string; date: string; description?: string }>
      } | null
    }>('/users/me'),

  profile: (id: number) =>
    http.get<unknown>(`/users/${id}`),

  updateProfile: (data: {
    nickname?: string
    avatarUrl?: string
    realName?: string
    studentId?: string
    major?: string
    bio?: string
    birthday?: string
    hometown?: string
    tags?: string[]
    socialLinks?: Record<string, string>
    timeline?: Array<{ title: string; date: string; description?: string }>
  }) => http.patch('/users/me', data),

  pendingUsers: (query?: { page?: number; pageSize?: number }) =>
    http.get<unknown>('/users/pending', query as Record<string, unknown>),

  list: (query?: { page?: number; pageSize?: number; keyword?: string }) =>
    http.get<unknown>('/users', query as Record<string, unknown>),

  approve: (id: number) =>
    http.post(`/users/${id}/approve`),

  reject: (id: number, reason?: string) =>
    http.post(`/users/${id}/reject`, { reason }),

  setRole: (id: number, role: string) =>
    http.patch(`/users/${id}/role`, { role }),

  ban: (id: number, reason?: string) =>
    http.post(`/users/${id}/ban`, { reason }),

  unban: (id: number) =>
    http.post(`/users/${id}/unban`),

  delete: (id: number) =>
    http.delete(`/users/${id}`),
}
