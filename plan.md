# 英才回响 (YingCai Echo) — 完整开发规划

> "For You. — With You. — Together"
> "To see. — To connect. — To support."

---

## 一、项目概述

面向班级全体同学的微信小程序社区，集生日祝福、班级文化、共创日志、树洞倾诉、活动组织于一体。

---

## 二、技术栈

| 层次 | 选型 | 说明 |
|------|------|------|
| 前端框架 | Taro 4.x + React 18 + TypeScript 5 | 专为微信小程序优化 |
| 状态管理 | Zustand + TanStack Query | 本地状态 + 服务端状态分离 |
| UI 组件库 | NutUI-React | 京东出品，Taro 专属 |
| 后端框架 | NestJS (Node.js + TypeScript) | 模块化 DI，权限装饰器友好 |
| ORM | Prisma | 类型安全 Schema + 自动迁移 |
| 主数据库 | MySQL 8.0 | 关系型，事务支持 |
| 缓存 | Redis 7.x | Session / 热点缓存 / 限流 |
| 消息队列 | BullMQ (基于 Redis) | 生日推送定时任务 |
| 文件存储 | MinIO (自托管) | S3 兼容，预签名直传 |
| API 风格 | RESTful | 统一响应格式 |
| 推送方式 | 微信订阅消息 | 生日提醒、审核结果通知 |
| 进程守护 | PM2 | 自动重启、日志管理 |
| 反向代理 | Nginx | SSL 终止、限流、静态资源 |
| 包管理 | pnpm workspaces (Monorepo) | 前后端共享类型 |

---

## 三、项目目录结构

```
yingcai-echo/
├── apps/
│   ├── mini/                        # Taro 前端小程序
│   │   ├── src/
│   │   │   ├── pages/
│   │   │   │   ├── home/            # 首页
│   │   │   │   ├── birthday/        # 生日墙
│   │   │   │   ├── culture/         # 班级文化
│   │   │   │   ├── diary/           # 班级日志（楼层共创）
│   │   │   │   ├── tree-hole/       # 树洞
│   │   │   │   ├── activity/        # 活动广场
│   │   │   │   ├── discussion/      # 讨论区
│   │   │   │   ├── profile/         # 个人主页
│   │   │   │   └── admin/           # 管理面板
│   │   │   ├── components/          # 公共组件
│   │   │   ├── store/               # Zustand stores
│   │   │   ├── services/            # API 请求封装
│   │   │   ├── hooks/               # 自定义 hooks
│   │   │   └── utils/
│   │   └── package.json
│   │
│   └── server/                      # NestJS 后端
│       ├── src/
│       │   ├── modules/
│       │   │   ├── auth/
│       │   │   ├── users/
│       │   │   ├── home/
│       │   │   ├── birthday/
│       │   │   ├── culture/
│       │   │   ├── diary/           # 含楼层管理
│       │   │   ├── tree-hole/
│       │   │   ├── activity/
│       │   │   ├── discussion/
│       │   │   ├── comments/
│       │   │   ├── likes/
│       │   │   ├── media/
│       │   │   ├── notify/
│       │   │   └── admin/
│       │   ├── common/
│       │   │   ├── guards/          # JwtAuthGuard / RolesGuard / ApprovedGuard
│       │   │   ├── decorators/
│       │   │   ├── interceptors/
│       │   │   ├── filters/
│       │   │   └── dto/
│       │   ├── prisma/
│       │   └── config/
│       ├── prisma/
│       │   ├── schema.prisma
│       │   └── migrations/
│       └── package.json
│
├── packages/
│   └── shared-types/                # 前后端共享 TypeScript 类型
│       └── src/
│           ├── user.types.ts
│           ├── content.types.ts
│           └── api.types.ts
│
└── package.json                     # pnpm workspaces 根配置
```

---

## 四、角色权限体系

### 层级

```
SUPER_ADMIN > ADMIN_L2 > ADMIN_L1 > CLASS_OFFICER > MEMBER
```

### 能力矩阵

| 能力 | MEMBER | CLASS_OFFICER | ADMIN_L1 | ADMIN_L2 | SUPER_ADMIN |
|------|:------:|:-------------:|:--------:|:--------:|:-----------:|
| 查看已发布内容 | ✓ | ✓ | ✓ | ✓ | ✓ |
| 发布内容（待审核） | ✓ | ✓ | ✓ | ✓ | ✓ |
| 给日志加楼（待审核） | ✓ | ✓ | ✓ | ✓ | ✓ |
| 直接发布（跳审核） | ✗ | ✓ | ✓ | ✓ | ✓ |
| 封楼（关闭日志继续添楼） | ✗ | ✓ | ✓ | ✓ | ✓ |
| 审核内容/楼层 | ✗ | ✓部分 | ✓ | ✓ | ✓ |
| 审核树洞内容 | ✗ | ✗ | ✓ | ✓ | ✓ |
| 删除他人内容/楼层 | ✗ | ✗ | ✓ | ✓ | ✓ |
| 查看树洞真实作者 | ✗ | ✗ | ✗ | ✓ | ✓ |
| 审批新成员注册 | ✗ | ✗ | ✗ | ✓ | ✓ |
| 修改成员角色 | ✗ | ✗ | ✗ | ✓ | ✓ |
| 封禁用户 | ✗ | ✗ | ✗ | ✓ | ✓ |
| 发布/编辑公告 | ✗ | ✓ | ✓ | ✓ | ✓ |
| 修改班级文化信息 | ✗ | ✓ | ✗ | ✓ | ✓ |
| 查看审核日志 | ✗ | ✗ | ✓ | ✓ | ✓ |
| 系统配置 | ✗ | ✗ | ✗ | ✗ | ✓ |

---

## 五、功能模块详解

### 5.1 首页
- 班级公告（支持置顶、设置有效期）
- 日推 / 周推（题目、歌曲、鸡汤）
- 近期活动预告
- 今日生日提醒横幅

### 5.2 生日墙
- 全班生日月历（月视图，当日高亮）
- 即将到来的生日列表（7 天内）
- 发送生日祝福（支持匿名祝福）
- 微信订阅消息推送（生日当天 08:00）

### 5.3 班级文化
- 班名 / 班徽 / 班旗展示
- 班级简介与历史
- 由 CLASS_OFFICER / ADMIN_L2 维护

### 5.4 班级日志（楼层共创）

这是本项目的核心特色功能，采用**楼层制共创**模式。

#### 概念说明
- **日志主题（Thread）**：任何人均可发起一个日志主题，如"2024 年秋游"、"宿舍日常"
- **楼层（Floor）**：成员在同一主题下按楼层顺序依次添加内容
  - 1 楼：主题创建者的首篇内容
  - 2 楼、3 楼……：其他成员陆续续写
- **封楼**：CLASS_OFFICER / ADMIN 可关闭某主题的续写入口

#### 交互设计
```
[日志主题列表]
  ├── 《秋游记》  已更新到 23 楼  3人参与
  ├── 《毕业季》  已更新到 8 楼   5人参与
  └── [+ 发起新主题]

[日志详情页]
  ┌─────────────────────────────┐
  │ 《秋游记》                   │
  │ 23 楼 · 3 人参与 · 102 次阅读 │
  └─────────────────────────────┘

  ── 1F ── 小明 ───────────────
  今天我们去了……（正文）
  [图片] [图片]
  ❤ 12  💬 3
  ─────────────────────────────

  ── 2F ── 小红 ───────────────
  接着小明的内容……
  ❤ 8
  ─────────────────────────────

  ── 23F ── 小李 ──────────────
  最后补充一下……
  ❤ 5
  ─────────────────────────────

  [✏ 我也来写一楼]
```

#### 审核规则
- 新主题：提交后进入审核（CLASS_OFFICER 可直接发布）
- 每个楼层独立审核，不影响已发布的其他楼层
- 被拒楼层不计入楼号（楼号连续显示审核通过的楼层）

### 5.5 树洞
- 匿名发布（默认匿名，可选实名）
- 内容经 ADMIN_L1 审核后发布
- 数据库存真实作者，API 层匿名化
- ADMIN_L2+ 可溯源（强制记录 AuditLog）

### 5.6 讨论区
- 发起话题讨论
- 按标签筛选
- 评论/点赞/引用回复

### 5.7 活动广场
- 发起活动（约饭 / 打球 / 跑步 / 学习 / 其他）
- 设置时间、地点、人数上限
- 一键报名 / 取消报名
- 实时参与人数展示
- 活动满员自动关闭报名

### 5.8 个人主页
- 头像、昵称、自我介绍
- 个人标签（可自定义）
- 个人时间轴（可添加重要事件）
- 我的日志楼层 / 我发起的活动

### 5.9 管理面板（小程序内）
- 待审核内容统一收口（日志主题 / 楼层 / 树洞 / 活动）
- 用户管理（待审批列表 / 角色调整 / 封禁）
- 审核操作日志查看
- 数据统计（发帖量、活跃用户、楼层数等）

---

## 六、数据库 Schema（Prisma）

```prisma
// ─── 枚举 ─────────────────────────────────────────────────

enum Role {
  MEMBER
  CLASS_OFFICER
  ADMIN_L1
  ADMIN_L2
  SUPER_ADMIN
}

enum ApprovalStatus {
  PENDING
  APPROVED
  REJECTED
}

enum ContentStatus {
  DRAFT
  PENDING_REVIEW
  PUBLISHED
  REJECTED
  ARCHIVED
}

enum DiaryStatus {
  OPEN       // 开放续写
  CLOSED     // 封楼，不可再添楼
  ARCHIVED   // 归档
}

enum ActivityStatus {
  OPEN
  FULL
  CLOSED
  CANCELLED
}

// ─── 用户与认证 ─────────────────────────────────────────────

model User {
  id             Int            @id @default(autoincrement())
  openid         String         @unique
  unionid        String?        @unique
  nickname       String
  avatarUrl      String?
  role           Role           @default(MEMBER)
  approvalStatus ApprovalStatus @default(PENDING)
  approvedBy     Int?
  approvedAt     DateTime?
  isActive       Boolean        @default(true)
  createdAt      DateTime       @default(now())
  updatedAt      DateTime       @updatedAt
  deletedAt      DateTime?

  profile              UserProfile?
  diaryThreads         ClassDiary[]         // 发起的日志主题
  diaryFloors          DiaryFloor[]         // 参与写的楼层
  treeHolePosts        TreeHolePost[]
  comments             Comment[]
  likes                Like[]
  activities           ActivityParticipant[]
  organizedActivities  Activity[]
  birthdayWishes       BirthdayWish[]       @relation("WishSender")
  receivedWishes       BirthdayWish[]       @relation("WishReceiver")
  subscribeTokens      SubscribeToken[]
  announcements        Announcement[]
  auditLogs            AuditLog[]
  discussions          Discussion[]

  @@map("users")
}

model UserProfile {
  id          Int       @id @default(autoincrement())
  userId      Int       @unique
  realName    String?
  studentId   String?
  major       String?
  bio         String?   @db.Text
  birthday    DateTime?
  hometown    String?
  tags        String?   // JSON: ["摄影", "篮球"]
  socialLinks String?   // JSON: {"github": "..."}
  timeline    String?   // JSON: [{title, date, desc}]
  createdAt   DateTime  @default(now())
  updatedAt   DateTime  @updatedAt

  user        User      @relation(fields: [userId], references: [id])

  @@map("user_profiles")
}

// ─── 首页模块 ────────────────────────────────────────────────

model Announcement {
  id          Int           @id @default(autoincrement())
  title       String
  content     String        @db.Text
  isPinned    Boolean       @default(false)
  authorId    Int
  status      ContentStatus @default(PUBLISHED)
  expiresAt   DateTime?
  createdAt   DateTime      @default(now())
  updatedAt   DateTime      @updatedAt
  deletedAt   DateTime?

  author      User          @relation(fields: [authorId], references: [id])

  @@map("announcements")
}

model DailyRecommendation {
  id        Int      @id @default(autoincrement())
  date      DateTime @db.Date
  type      String   // "PROBLEM" | "SONG" | "QUOTE"
  title     String
  content   String   @db.Text
  sourceUrl String?
  metadata  String?  // JSON
  createdAt DateTime @default(now())
  updatedAt DateTime @updatedAt

  @@unique([date, type])
  @@map("daily_recommendations")
}

// ─── 生日模块 ────────────────────────────────────────────────

model BirthdayWish {
  id          Int       @id @default(autoincrement())
  senderId    Int
  receiverId  Int
  content     String    @db.Text
  isAnonymous Boolean   @default(false)
  createdAt   DateTime  @default(now())
  deletedAt   DateTime?

  sender      User      @relation("WishSender", fields: [senderId], references: [id])
  receiver    User      @relation("WishReceiver", fields: [receiverId], references: [id])

  @@map("birthday_wishes")
}

model SubscribeToken {
  id         Int      @id @default(autoincrement())
  userId     Int
  templateId String
  count      Int      @default(1)
  createdAt  DateTime @default(now())
  updatedAt  DateTime @updatedAt

  user       User     @relation(fields: [userId], references: [id])

  @@unique([userId, templateId])
  @@map("subscribe_tokens")
}

// ─── 班级文化模块 ────────────────────────────────────────────

model ClassCulture {
  id           Int       @id @default(autoincrement())
  className    String
  slogan       String?
  emblemUrl    String?
  flagUrl      String?
  introduction String?   @db.Text
  foundedAt    DateTime?
  updatedAt    DateTime  @updatedAt

  @@map("class_culture")
}

// ─── 班级日志模块（楼层共创）────────────────────────────────

model ClassDiary {
  id             Int           @id @default(autoincrement())
  creatorId      Int
  title          String
  description    String?       @db.Text  // 主题引言/说明
  coverImage     String?
  tags           String?       // JSON array
  status         DiaryStatus   @default(OPEN)
  approvalStatus ContentStatus @default(PENDING_REVIEW)  // 主题审核状态
  floorCount     Int           @default(0)   // 已发布的楼层数
  viewCount      Int           @default(0)
  publishedAt    DateTime?
  createdAt      DateTime      @default(now())
  updatedAt      DateTime      @updatedAt
  deletedAt      DateTime?

  creator        User          @relation(fields: [creatorId], references: [id])
  floors         DiaryFloor[]
  comments       Comment[]     @relation("DiaryComments")

  @@map("class_diaries")
}

model DiaryFloor {
  id          Int           @id @default(autoincrement())
  diaryId     Int
  authorId    Int
  floorNumber Int           // 楼层号（仅计已发布楼层）
  content     String        @db.Text
  imageUrls   String?       // JSON array of MinIO URLs
  status      ContentStatus @default(PENDING_REVIEW)
  publishedAt DateTime?
  createdAt   DateTime      @default(now())
  updatedAt   DateTime      @updatedAt
  deletedAt   DateTime?

  diary       ClassDiary    @relation(fields: [diaryId], references: [id])
  author      User          @relation(fields: [authorId], references: [id])
  likes       Like[]        @relation("FloorLikes")

  @@unique([diaryId, floorNumber])  // 同一日志内楼层号唯一
  @@map("diary_floors")
}

// ─── 树洞模块 ────────────────────────────────────────────────

model TreeHolePost {
  id          Int           @id @default(autoincrement())
  authorId    Int           // 数据库存真实作者，API 层匿名化
  content     String        @db.Text
  isAnonymous Boolean       @default(true)
  status      ContentStatus @default(PENDING_REVIEW)
  viewCount   Int           @default(0)
  createdAt   DateTime      @default(now())
  updatedAt   DateTime      @updatedAt
  deletedAt   DateTime?

  author      User          @relation(fields: [authorId], references: [id])
  comments    Comment[]     @relation("TreeHoleComments")
  likes       Like[]        @relation("TreeHoleLikes")

  @@map("tree_hole_posts")
}

// ─── 讨论区模块 ──────────────────────────────────────────────

model Discussion {
  id          Int           @id @default(autoincrement())
  authorId    Int
  title       String
  content     String        @db.Text
  tags        String?
  status      ContentStatus @default(PENDING_REVIEW)
  viewCount   Int           @default(0)
  isPinned    Boolean       @default(false)
  publishedAt DateTime?
  createdAt   DateTime      @default(now())
  updatedAt   DateTime      @updatedAt
  deletedAt   DateTime?

  author      User          @relation(fields: [authorId], references: [id])
  comments    Comment[]     @relation("DiscussionComments")
  likes       Like[]        @relation("DiscussionLikes")

  @@map("discussions")
}

// ─── 活动广场模块 ────────────────────────────────────────────

model Activity {
  id              Int                  @id @default(autoincrement())
  organizerId     Int
  title           String
  description     String               @db.Text
  coverImage      String?
  type            String               // "MEAL"|"SPORT"|"RUNNING"|"STUDY"|"OTHER"
  location        String?
  startTime       DateTime
  endTime         DateTime?
  maxParticipants Int?
  currentCount    Int                  @default(0)
  status          ActivityStatus       @default(OPEN)
  approvalStatus  ContentStatus        @default(PENDING_REVIEW)
  createdAt       DateTime             @default(now())
  updatedAt       DateTime             @updatedAt
  deletedAt       DateTime?

  organizer       User                 @relation(fields: [organizerId], references: [id])
  participants    ActivityParticipant[]
  comments        Comment[]            @relation("ActivityComments")
  likes           Like[]               @relation("ActivityLikes")

  @@map("activities")
}

model ActivityParticipant {
  id         Int      @id @default(autoincrement())
  activityId Int
  userId     Int
  joinedAt   DateTime @default(now())
  status     String   @default("JOINED") // "JOINED" | "CANCELLED"

  activity   Activity @relation(fields: [activityId], references: [id])
  user       User     @relation(fields: [userId], references: [id])

  @@unique([activityId, userId])
  @@map("activity_participants")
}

// ─── 通用：评论 / 点赞 ──────────────────────────────────────

model Comment {
  id           Int        @id @default(autoincrement())
  authorId     Int
  content      String     @db.Text
  isAnonymous  Boolean    @default(false)
  parentId     Int?       // 二级回复

  // 多态目标
  targetType   String     // "DIARY" | "TREE_HOLE" | "DISCUSSION" | "ACTIVITY"
  diaryId      Int?
  treeHoleId   Int?
  discussionId Int?
  activityId   Int?

  status       ContentStatus @default(PUBLISHED)
  createdAt    DateTime   @default(now())
  updatedAt    DateTime   @updatedAt
  deletedAt    DateTime?

  author       User       @relation(fields: [authorId], references: [id])
  parent       Comment?   @relation("CommentReplies", fields: [parentId], references: [id])
  replies      Comment[]  @relation("CommentReplies")
  diary        ClassDiary?    @relation("DiaryComments", fields: [diaryId], references: [id])
  treeHole     TreeHolePost?  @relation("TreeHoleComments", fields: [treeHoleId], references: [id])
  discussion   Discussion?    @relation("DiscussionComments", fields: [discussionId], references: [id])
  activity     Activity?      @relation("ActivityComments", fields: [activityId], references: [id])

  @@map("comments")
}

model Like {
  id           Int      @id @default(autoincrement())
  userId       Int
  targetType   String   // "FLOOR" | "TREE_HOLE" | "DISCUSSION" | "ACTIVITY"
  floorId      Int?     // 日志以楼层为单位点赞
  treeHoleId   Int?
  discussionId Int?
  activityId   Int?
  createdAt    DateTime @default(now())

  user         User         @relation(fields: [userId], references: [id])
  floor        DiaryFloor?  @relation("FloorLikes", fields: [floorId], references: [id])
  treeHole     TreeHolePost? @relation("TreeHoleLikes", fields: [treeHoleId], references: [id])
  discussion   Discussion?  @relation("DiscussionLikes", fields: [discussionId], references: [id])
  activity     Activity?    @relation("ActivityLikes", fields: [activityId], references: [id])

  @@unique([userId, targetType, floorId])
  @@unique([userId, targetType, treeHoleId])
  @@unique([userId, targetType, discussionId])
  @@unique([userId, targetType, activityId])
  @@map("likes")
}

// ─── 审核日志 ────────────────────────────────────────────────

model AuditLog {
  id         Int      @id @default(autoincrement())
  operatorId Int
  action     String   // "APPROVE_USER"|"REJECT_CONTENT"|"VIEW_ANON_AUTHOR"|...
  targetType String
  targetId   Int
  reason     String?
  metadata   String?  // JSON
  createdAt  DateTime @default(now())

  operator   User     @relation(fields: [operatorId], references: [id])

  @@map("audit_logs")
}
```

---

## 七、API 路由设计

### 统一响应格式

```json
{
  "code": 0,
  "message": "success",
  "data": {},
  "timestamp": "2026-03-07T00:00:00Z"
}
```

### 完整路由总览

```
/api/v1
│
├── /auth
│   ├── POST   /login              # 微信 code → JWT
│   ├── POST   /refresh            # 刷新 Token
│   └── POST   /logout
│
├── /users
│   ├── GET    /me
│   ├── PATCH  /me
│   ├── GET    /:id/profile
│   ├── GET    /pending            # [ADMIN_L2] 待审批列表
│   ├── POST   /:id/approve        # [ADMIN_L2]
│   ├── POST   /:id/reject         # [ADMIN_L2]
│   ├── PATCH  /:id/role           # [ADMIN_L2]
│   └── POST   /:id/ban            # [ADMIN_L2]
│
├── /home
│   ├── GET    /announcements
│   ├── POST   /announcements      # [CLASS_OFFICER+]
│   ├── PATCH  /announcements/:id  # [CLASS_OFFICER+]
│   ├── DELETE /announcements/:id  # [ADMIN_L1+]
│   └── GET    /recommendations/today
│
├── /birthdays
│   ├── GET    /calendar
│   ├── GET    /upcoming
│   ├── GET    /:userId/wishes
│   ├── POST   /:userId/wishes
│   └── POST   /subscribe
│
├── /culture
│   ├── GET    /
│   └── PATCH  /                   # [CLASS_OFFICER / ADMIN_L2]
│
├── /diaries                       # 班级日志主题
│   ├── GET    /                   # 主题列表
│   ├── POST   /                   # 发起新主题
│   ├── GET    /:id                # 主题详情（含楼层列表）
│   ├── PATCH  /:id                # 编辑主题信息（仅创建者/admin）
│   ├── DELETE /:id                # 删除主题（仅 ADMIN_L1+）
│   ├── POST   /:id/close          # [CLASS_OFFICER+] 封楼
│   ├── POST   /:id/reopen         # [CLASS_OFFICER+] 重新开放
│   ├── GET    /pending            # [ADMIN_L1+] 待审核主题列表
│   ├── POST   /:id/approve        # [ADMIN_L1+] 审核主题通过
│   ├── POST   /:id/reject         # [ADMIN_L1+] 审核主题拒绝
│   │
│   └── /:id/floors                # 楼层子资源
│       ├── GET    /               # 获取该主题所有楼层（分页）
│       ├── POST   /               # 添加新楼层（续写）
│       ├── GET    /:floorId       # 获取单层详情
│       ├── PATCH  /:floorId       # 编辑楼层（仅作者/admin，未发布前）
│       ├── DELETE /:floorId       # 删除楼层（仅 ADMIN_L1+）
│       ├── GET    /pending        # [ADMIN_L1+] 待审核楼层
│       ├── POST   /:floorId/approve  # [ADMIN_L1+] 审核楼层通过
│       └── POST   /:floorId/reject   # [ADMIN_L1+] 审核楼层拒绝
│
├── /tree-hole
│   ├── GET    /
│   ├── POST   /
│   ├── GET    /:id
│   ├── DELETE /:id                # [作者（软删）/ ADMIN_L1]
│   ├── GET    /pending            # [ADMIN_L1+]
│   ├── POST   /:id/approve        # [ADMIN_L1+]
│   ├── POST   /:id/reject         # [ADMIN_L1+]
│   └── GET    /:id/author         # [ADMIN_L2+] 溯源（记录 AuditLog）
│
├── /discussions
│   ├── GET    /
│   ├── POST   /
│   ├── GET    /:id
│   ├── PATCH  /:id
│   ├── DELETE /:id
│   ├── GET    /pending            # [ADMIN_L1+]
│   ├── POST   /:id/approve
│   └── POST   /:id/reject
│
├── /activities
│   ├── GET    /
│   ├── POST   /
│   ├── GET    /:id
│   ├── PATCH  /:id
│   ├── DELETE /:id
│   ├── POST   /:id/join
│   ├── POST   /:id/leave
│   ├── GET    /:id/participants
│   ├── GET    /pending            # [ADMIN_L1+]
│   ├── POST   /:id/approve
│   └── POST   /:id/reject
│
├── /comments
│   ├── GET    /                   # ?targetType=&targetId=
│   ├── POST   /
│   └── DELETE /:id
│
├── /likes
│   ├── POST   /                   # {targetType, targetId}
│   └── DELETE /                   # {targetType, targetId}
│
├── /media
│   └── POST   /upload             # 获取 MinIO 预签名 URL
│
└── /admin
    ├── GET    /audit-logs         # [ADMIN_L1+]
    ├── GET    /stats              # [ADMIN_L2+]
    └── GET    /pending-summary    # [ADMIN_L1+] 各模块待审核数量汇总
```

---

## 八、班级日志楼层审核流程

```
用户提交新楼层
      │
      ▼
[FloorStatus: PENDING_REVIEW]
      │
      ├─ CLASS_OFFICER / ADMIN+ → 直接 [PUBLISHED]
      │    └─ floorNumber = diary.floorCount + 1
      │    └─ diary.floorCount += 1
      │
      └─ 普通用户 → ADMIN_L1 审核队列
            │
            ├─ 通过 → [PUBLISHED]
            │    └─ 分配 floorNumber（取当前最大楼层号 + 1）
            │    └─ diary.floorCount += 1
            │    └─ 通知作者
            │
            └─ 拒绝 → [REJECTED]
                 └─ floorNumber 不分配（楼号不占位）
                 └─ 通知作者及拒绝原因
```

**注意**：楼层号在审核通过时分配，防止因拒绝导致楼号不连续。

---

## 九、关键技术说明

### 9.1 微信登录流程

```
前端                    后端                    微信服务器
 │── wx.login() ───────>│                           │
 │<── code ────────────│                           │
 │── POST /auth/login ─>│── jscode2session ────────>│
 │   {code}             │<── {openid, session_key} ─│
 │                      │ 签发 JWT (RS256)           │
 │<── {accessToken,    │                           │
 │     refreshToken} ──│                           │
```

- `session_key` 仅用于解密 encryptedData，不持久化存储
- JWT access_token 有效期 2h，refresh_token 7d
- 登出时将 access_token 加入 Redis 黑名单

### 9.2 树洞匿名保障

- `TreeHolePost.authorId` 在数据库层存储真实 userId
- `TreeHoleService.findAll()` / `findOne()` 使用 Prisma `omit: { authorId: true }`
- Response DTO 不含 `authorId` 字段
- 若 `isAnonymous=true`，返回固定匿名对象替代 author 信息
- ADMIN_L2+ 调用 `/tree-hole/:id/author` 接口，每次调用强制写 AuditLog

### 9.3 楼层并发写入安全

多人同时提交新楼层时，楼号分配通过数据库事务保证：

```typescript
// DiaryService.approveFloor()
await prisma.$transaction(async (tx) => {
  const diary = await tx.classediary.findUnique({
    where: { id: diaryId },
    select: { floorCount: true, status: true }
  });

  if (diary.status !== 'OPEN') throw new Error('日志已封楼');

  const nextFloor = diary.floorCount + 1;

  await tx.diaryFloor.update({
    where: { id: floorId },
    data: { status: 'PUBLISHED', floorNumber: nextFloor, publishedAt: new Date() }
  });

  await tx.classediary.update({
    where: { id: diaryId },
    data: { floorCount: nextFloor }
  });
});
```

### 9.4 图片上传（MinIO 预签名直传）

```
前端               后端                MinIO
 │── POST /media/upload ──>│               │
 │   {filename, mimeType}  │               │
 │                         │ 生成预签名 URL  │
 │<── {presignedUrl, key} ─│               │
 │── PUT presignedUrl ─────────────────>  │
 │   （直接传文件，不经后端）│               │
 │<── 200 OK ──────────────────────────── │
 │                         │               │
 │ 将 key 存入楼层/帖子字段  │               │
```

预签名 URL 有效期 15 分钟，文件类型限制 `image/*`，大小上限 10MB。

### 9.5 小程序分包策略（控制主包 ≤ 2MB）

```
主包：首页、Tab Bar、登录/等待审批页
分包：
  - subpackage/birthday   : 生日墙相关
  - subpackage/content    : 日志、树洞、讨论区
  - subpackage/activity   : 活动广场
  - subpackage/admin      : 管理面板（仅 ADMIN 角色预加载）
  - subpackage/culture    : 班级文化
  - subpackage/profile    : 个人主页
```

### 9.6 核心数据库索引

```sql
-- 用户查询
CREATE INDEX idx_users_openid        ON users(openid);
CREATE INDEX idx_users_approval      ON users(approval_status, created_at);

-- 日志主题
CREATE INDEX idx_diaries_status      ON class_diaries(approval_status, created_at DESC);

-- 楼层
CREATE INDEX idx_floors_diary        ON diary_floors(diary_id, floor_number);
CREATE INDEX idx_floors_status       ON diary_floors(diary_id, status);
CREATE INDEX idx_floors_author       ON diary_floors(author_id);

-- 树洞
CREATE INDEX idx_treehole_status     ON tree_hole_posts(status, created_at DESC);

-- 活动
CREATE INDEX idx_activities_status   ON activities(status, start_time);

-- 生日（按月日查询）
CREATE INDEX idx_birthday_monthday   ON user_profiles(MONTH(birthday), DAY(birthday));

-- 审核日志
CREATE INDEX idx_audit_operator      ON audit_logs(operator_id, created_at DESC);
```

### 9.7 安全加固清单

- JWT 使用 RS256 非对称签名
- Nginx 层限流：登录接口 5次/分钟/IP
- NestJS `ThrottlerGuard` 应用级二次限流
- 文件上传 MIME 白名单校验 + 大小限制
- Prisma 参数化查询，防 SQL 注入
- 所有管理敏感操作记录 AuditLog
- 树洞溯源接口独立权限，强制日志记录

---

## 十、开发阶段规划

### Phase 0 — 基础设施（Week 1-2）

- [ ] 服务器配置：Nginx + SSL (Let's Encrypt) + PM2
- [ ] 初始化 NestJS Monorepo（pnpm workspaces）
- [ ] 初始化 Taro 项目，配置 ESLint + Prettier + Husky
- [ ] 部署 MySQL + Redis + MinIO
- [ ] 完成 Prisma Schema + 首次 migrate
- [ ] BullMQ 基础连接
- [ ] CI/CD 配置（push → 自动部署）

**里程碑**：基础 Hello World API 前后端联通，数据库表结构就位

---

### Phase 1 — 认证与用户系统（Week 3-5）

- [ ] 后端：微信 OAuth 流程（code → openid → JWT）
- [ ] 后端：JWT 黑名单（Redis）
- [ ] 后端：新用户待审批流程 + ADMIN_L2 审批接口
- [ ] 后端：`JwtAuthGuard` / `RolesGuard` / `ApprovedMemberGuard`
- [ ] 前端：微信登录 → 新用户引导 → 待审批状态页
- [ ] 前端：Zustand JWT 存储 + Token 自动刷新
- [ ] 前端：个人主页基础（头像/昵称/Bio/标签/时间轴）

**里程碑**：注册-审批-登录全流程演示，权限拦截生效

---

### Phase 2 — 内容基础模块（Week 6-9）

**Week 6-7：首页 + 班级文化**
- [ ] 公告 CRUD（含置顶）
- [ ] 今日推荐（手动录入 + 定时发布）
- [ ] 班级文化页面（班名/班徽/班旗）
- [ ] 前端首页布局

**Week 7-9：班级日志（楼层共创）**
- [ ] 后端：日志主题 CRUD + 审核状态机
- [ ] 后端：楼层 CRUD + 审核（含事务分配楼号）
- [ ] 后端：封楼 / 重开接口
- [ ] 前端：日志主题列表（楼数/参与人数展示）
- [ ] 前端：日志详情页（楼层瀑布流渲染）
- [ ] 前端：添加楼层编辑器（富文本 + 图片上传）
- [ ] 前端：楼层独立点赞交互

**里程碑**：楼层共创功能完整演示（发起→审核→续楼→封楼）

---

### Phase 3 — 树洞 + 社交互动（Week 10-12）

**Week 10：树洞**
- [ ] 后端：树洞 CRUD + 严格匿名处理
- [ ] 后端：ADMIN_L2+ 溯源接口（AuditLog）
- [ ] 前端：树洞列表（匿名头像统一样式）
- [ ] 前端：匿名开关 UI

**Week 11：评论 + 点赞**
- [ ] 后端：通用评论（多态 targetType，支持二级回复）
- [ ] 后端：通用点赞（含楼层点赞）
- [ ] 前端：评论组件复用

**Week 12：讨论区 + 活动广场**
- [ ] 讨论区 CRUD + 审核
- [ ] 活动 CRUD + 报名（事务防超员）+ 审核

**里程碑**：全模块内容发布-审核-互动闭环

---

### Phase 4 — 生日墙 + 推送（Week 13-16）

- [ ] 生日日历（月历视图）
- [ ] 即将到来的生日列表
- [ ] 生日祝福（支持匿名祝福）
- [ ] BullMQ 定时任务（每日 08:00 扫描当天生日）
- [ ] 微信订阅消息封装 + SubscribeToken 管理
- [ ] 前端关键节点嵌入订阅授权引导

**里程碑**：生日当天自动推送演示成功

---

### Phase 5 — 管理后台 + 测试上线（Week 17-20）

**Week 17-18：管理面板完善**
- [ ] 待审核内容统一收口（各模块数量汇总）
- [ ] 用户管理完整 UI（审批/角色/封禁）
- [ ] AuditLog 查看界面

**Week 19：测试与优化**
- [ ] 核心 Service 层单元测试（Jest）
- [ ] 关键路径 E2E 测试（Supertest）
- [ ] Taro 分包配置优化
- [ ] 接口限流配置

**Week 20：上线**
- [ ] 小程序隐私政策 + 用户协议
- [ ] 提交微信审核
- [ ] 生产环境数据库备份（mysqldump + cron）
- [ ] 监控告警（Uptime Kuma 自托管）

**里程碑**：通过微信审核，正式发布

---

## 十一、风险与应对

| 风险 | 等级 | 应对 |
|------|------|------|
| 楼号并发分配冲突 | 高 | 数据库事务 + `SELECT ... FOR UPDATE` |
| 树洞匿名性代码漏洞 | 高 | PR 必须 Code Review；AuditLog 追踪每次溯源 |
| 小程序包体积超 2MB | 中 | 分包策略从 Phase 0 规划；禁止大体积三方库 |
| 微信订阅授权率低 | 中 | 在关键场景（活动报名、生日临近）多次引导 |
| 内容违规 | 高 | 审核前置；接入微信内容安全 API（可选） |
| 单点故障（自托管） | 中 | 定期备份 + Uptime Kuma 告警 + 快速恢复文档 |

---

*文档版本：v1.1 | 更新时间：2026-03-07*
