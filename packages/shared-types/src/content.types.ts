import { ContentStatus, DiaryStatus, ActivityStatus, ActivityType } from './enums'
import { UserBrief } from './user.types'

// ─── 公告 ────────────────────────────────────────────────────

export interface Announcement {
  id: number
  title: string
  content: string
  isPinned: boolean
  author: UserBrief
  expiresAt?: string
  createdAt: string
}

// ─── 日推 ────────────────────────────────────────────────────

export interface DailyRecommendation {
  id: number
  date: string
  type: 'PROBLEM' | 'SONG' | 'QUOTE'
  title: string
  content: string
  sourceUrl?: string
  metadata?: Record<string, unknown>
}

// ─── 班级日志（主题）────────────────────────────────────────

export interface ClassDiarySummary {
  id: number
  title: string
  description?: string
  coverImage?: string
  tags: string[]
  status: DiaryStatus
  floorCount: number
  viewCount: number
  creator: UserBrief
  participantCount: number
  latestFloorAt?: string
  createdAt: string
}

export interface ClassDiaryDetail extends ClassDiarySummary {
  floors: DiaryFloor[]
}

// ─── 楼层 ────────────────────────────────────────────────────

export interface DiaryFloor {
  id: number
  diaryId: number
  floorNumber: number
  author: UserBrief
  content: string
  imageUrls: string[]
  likeCount: number
  isLiked: boolean // 当前用户是否已点赞
  publishedAt: string
  createdAt: string
}

export interface DiaryFloorPending {
  id: number
  diaryId: number
  diaryTitle: string
  author: UserBrief
  content: string
  imageUrls: string[]
  status: ContentStatus
  createdAt: string
}

// ─── 树洞 ────────────────────────────────────────────────────

export interface TreeHolePost {
  id: number
  // author 仅在 isAnonymous=false 时有值，否则为 ANONYMOUS_USER
  author: UserBrief
  isAnonymous: boolean
  content: string
  likeCount: number
  isLiked: boolean
  commentCount: number
  createdAt: string
}

// ─── 讨论区 ──────────────────────────────────────────────────

export interface Discussion {
  id: number
  title: string
  content: string
  tags: string[]
  author: UserBrief
  viewCount: number
  likeCount: number
  isLiked: boolean
  commentCount: number
  isPinned: boolean
  createdAt: string
}

// ─── 活动广场 ────────────────────────────────────────────────

export interface Activity {
  id: number
  title: string
  description: string
  coverImage?: string
  type: ActivityType
  location?: string
  startTime: string
  endTime?: string
  maxParticipants?: number
  currentCount: number
  status: ActivityStatus
  organizer: UserBrief
  isJoined: boolean
  createdAt: string
}

// ─── 评论 ────────────────────────────────────────────────────

export interface Comment {
  id: number
  author: UserBrief
  content: string
  isAnonymous: boolean
  parentId?: number
  replies?: Comment[]
  createdAt: string
}

// ─── 生日 ────────────────────────────────────────────────────

export interface BirthdayUser {
  user: UserBrief
  birthday: string // "MM-DD" format
  daysUntil: number
}

export interface BirthdayWish {
  id: number
  sender: UserBrief
  isAnonymous: boolean
  content: string
  createdAt: string
}
