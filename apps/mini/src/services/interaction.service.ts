import { http, request } from './request'

export const interactionApi = {
  getComments: (targetType: string, targetId: number) =>
    http.get('/comments', { targetType, targetId }),

  addComment: (data: {
    content: string
    targetType: string
    isAnonymous?: boolean
    parentId?: number
    diaryId?: number
    treeHoleId?: number
    discussionId?: number
    activityId?: number
  }) => http.post<{ id: number }>('/comments', data),

  deleteComment: (id: number) =>
    http.delete(`/comments/${id}`),

  like: (data: {
    targetType: string
    floorId?: number
    treeHoleId?: number
    discussionId?: number
    activityId?: number
  }) => http.post('/likes', data),

  unlike: (data: {
    targetType: string
    floorId?: number
    treeHoleId?: number
    discussionId?: number
    activityId?: number
  }) => request({ url: '/likes', method: 'DELETE', data }),
}
