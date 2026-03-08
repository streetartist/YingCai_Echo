import { http } from './request'
import type { Discussion, PaginatedData } from '@yingcai/shared-types'

export const discussionApi = {
  list: (query?: { page?: number; pageSize?: number; keyword?: string; tag?: string }) =>
    http.get<PaginatedData<Discussion>>('/discussions', query as Record<string, unknown>),

  detail: (id: number) =>
    http.get<Discussion>(`/discussions/${id}`),

  create: (data: { title: string; content: string; tags?: string[] }) =>
    http.post<{ id: number; status: string }>('/discussions', data),

  pending: (query?: { page?: number; pageSize?: number }) =>
    http.get<PaginatedData<Discussion>>('/discussions/pending', query as Record<string, unknown>),

  approve: (id: number) =>
    http.post(`/discussions/${id}/approve`),

  reject: (id: number, reason?: string) =>
    http.post(`/discussions/${id}/reject`, { reason }),
}
