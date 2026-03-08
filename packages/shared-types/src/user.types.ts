import { Role, ApprovalStatus } from './enums'

export interface UserProfile {
  id: number
  userId: number
  realName?: string
  studentId?: string
  major?: string
  bio?: string
  birthday?: string // ISO date string
  hometown?: string
  tags: string[]
  socialLinks: Record<string, string>
  timeline: TimelineEvent[]
}

export interface TimelineEvent {
  title: string
  date: string
  description?: string
}

export interface UserBrief {
  id: number
  nickname: string
  avatarUrl?: string
  role: Role
}

export interface UserDetail extends UserBrief {
  approvalStatus: ApprovalStatus
  profile?: UserProfile
  createdAt: string
}

// 匿名用户（用于树洞）
export const ANONYMOUS_USER: UserBrief = {
  id: 0,
  nickname: '匿名同学',
  avatarUrl: undefined,
  role: Role.MEMBER,
}
