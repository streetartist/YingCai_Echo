import { http } from './request'
import type { TreeHolePost, PaginatedData } from '@yingcai/shared-types'

export const treeHoleApi = {
  list: (query?: { page?: number; pageSize?: number }) =>
    http.get<PaginatedData<TreeHolePost>>('/tree-hole', query as Record<string, unknown>),

  detail: (id: number) =>
    http.get<TreeHolePost>(`/tree-hole/${id}`),

  create: (data: { content: string; isAnonymous?: boolean }) =>
    http.post<{ id: number; status: string }>('/tree-hole', data),

  approve: (id: number) =>
    http.post(`/tree-hole/${id}/approve`),

  reject: (id: number, reason?: string) =>
    http.post(`/tree-hole/${id}/reject`, { reason }),

  pending: (query?: { page?: number; pageSize?: number }) =>
    http.get<PaginatedData<TreeHolePost>>('/tree-hole/pending', query as Record<string, unknown>),
}
