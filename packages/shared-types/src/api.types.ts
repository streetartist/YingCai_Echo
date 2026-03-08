// ─── 统一响应格式 ────────────────────────────────────────────

export interface ApiResponse<T = unknown> {
  code: number
  message: string
  data: T
  timestamp: string
}

export interface PaginatedData<T> {
  items: T[]
  total: number
  page: number
  pageSize: number
  hasMore: boolean
}

export type PaginatedResponse<T> = ApiResponse<PaginatedData<T>>

// ─── 分页请求参数 ────────────────────────────────────────────

export interface PaginationQuery {
  page?: number
  pageSize?: number
}

// ─── 认证 ────────────────────────────────────────────────────

export interface LoginRequest {
  code: string // 微信 wx.login() 返回的 code
  nickname?: string
  avatarUrl?: string
}

export interface LoginResponse {
  accessToken: string
  refreshToken: string
  isNewUser: boolean
  userId: number
  role: string
  approvalStatus: 'PENDING' | 'APPROVED' | 'REJECTED'
}

// ─── 内容审核通用 ─────────────────────────────────────────────

export interface ReviewRequest {
  reason?: string // 拒绝时必填
}

// ─── 点赞/取消点赞 ────────────────────────────────────────────

export interface LikeRequest {
  targetType: 'FLOOR' | 'TREE_HOLE' | 'DISCUSSION' | 'ACTIVITY'
  targetId: number
}

// ─── 评论 ────────────────────────────────────────────────────

export interface CreateCommentRequest {
  content: string
  targetType: 'DIARY' | 'TREE_HOLE' | 'DISCUSSION' | 'ACTIVITY'
  targetId: number
  parentId?: number
  isAnonymous?: boolean
}

// ─── 媒体上传 ────────────────────────────────────────────────

export interface UploadRequest {
  filename: string
  mimeType: string
}

export interface UploadResponse {
  presignedUrl: string
  key: string
  publicUrl: string
}
