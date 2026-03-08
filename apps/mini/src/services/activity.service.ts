import { http } from './request'
import type { Activity, PaginatedData } from '@yingcai/shared-types'

export const activityApi = {
  list: (query?: { page?: number; pageSize?: number; type?: string; status?: string }) =>
    http.get<PaginatedData<Activity>>('/activities', query as Record<string, unknown>),

  detail: (id: number) =>
    http.get<Activity & { participants: unknown[] }>(`/activities/${id}`),

  create: (data: {
    title: string
    description: string
    type: string
    startTime: string
    coverImage?: string
    location?: string
    endTime?: string
    maxParticipants?: number
  }) => http.post<{ id: number; status: string }>('/activities', data),

  join: (id: number) =>
    http.post<{ joined: boolean }>(`/activities/${id}/join`),

  leave: (id: number) =>
    http.post<{ joined: boolean }>(`/activities/${id}/leave`),

  approve: (id: number) =>
    http.post(`/activities/${id}/approve`),

  reject: (id: number, reason?: string) =>
    http.post(`/activities/${id}/reject`, { reason }),

  pending: (query?: { page?: number; pageSize?: number }) =>
    http.get<PaginatedData<Activity>>('/activities/pending', query as Record<string, unknown>),
}
