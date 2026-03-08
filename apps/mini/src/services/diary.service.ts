import { http } from './request'
import type {
  ClassDiarySummary,
  ClassDiaryDetail,
  DiaryFloor,
  PaginatedData,
} from '@yingcai/shared-types'

export interface CreateDiaryPayload {
  title: string
  description?: string
  coverImage?: string
  tags?: string[]
}

export interface CreateFloorPayload {
  content: string
  imageUrls?: string[]
}

export interface DiaryQuery {
  page?: number
  pageSize?: number
  keyword?: string
  tag?: string
  openOnly?: boolean
}

export const diaryApi = {
  // ─── 日志主题 ──────────────────────────────────────────────

  list: (query?: DiaryQuery) =>
    http.get<PaginatedData<ClassDiarySummary>>('/diaries', query as Record<string, unknown>),

  detail: (id: number) =>
    http.get<ClassDiaryDetail>(`/diaries/${id}`),

  create: (data: CreateDiaryPayload) =>
    http.post<ClassDiarySummary>('/diaries', data),

  update: (id: number, data: Partial<CreateDiaryPayload>) =>
    http.patch<ClassDiarySummary>(`/diaries/${id}`, data),

  close: (id: number) =>
    http.post(`/diaries/${id}/close`),

  reopen: (id: number) =>
    http.post(`/diaries/${id}/reopen`),

  // 审核（管理员）
  approve: (id: number) =>
    http.post(`/diaries/${id}/approve`),

  reject: (id: number, reason?: string) =>
    http.post(`/diaries/${id}/reject`, { reason }),

  // ─── 楼层 ──────────────────────────────────────────────────

  floors: (diaryId: number, query?: { page?: number; pageSize?: number }) =>
    http.get<PaginatedData<DiaryFloor>>(`/diaries/${diaryId}/floors`, query as Record<string, unknown>),

  addFloor: (diaryId: number, data: CreateFloorPayload) =>
    http.post<DiaryFloor>(`/diaries/${diaryId}/floors`, data),

  updateFloor: (diaryId: number, floorId: number, data: Partial<CreateFloorPayload>) =>
    http.patch<DiaryFloor>(`/diaries/${diaryId}/floors/${floorId}`, data),

  deleteFloor: (diaryId: number, floorId: number) =>
    http.delete(`/diaries/${diaryId}/floors/${floorId}`),

  approveFloor: (diaryId: number, floorId: number) =>
    http.post(`/diaries/${diaryId}/floors/${floorId}/approve`),

  rejectFloor: (diaryId: number, floorId: number, reason?: string) =>
    http.post(`/diaries/${diaryId}/floors/${floorId}/reject`, { reason }),

  // 待审核列表（管理员）
  pendingDiaries: (query?: { page?: number; pageSize?: number }) =>
    http.get<PaginatedData<ClassDiarySummary>>('/diaries/pending', query as Record<string, unknown>),

  pendingFloors: (diaryId: number, query?: { page?: number; pageSize?: number }) =>
    http.get<PaginatedData<DiaryFloor>>(
      `/diaries/${diaryId}/floors/pending`,
      query as Record<string, unknown>,
    ),
}
