# 英才回响 · YingCai Echo

> **For You. — With You. — Together**
> To see. — To connect. — To support.

一款专为班级打造的社区 App，记录共同成长的每一个瞬间。

---

## 功能模块

| 模块 | 说明 |
|------|------|
| 🏠 首页 | 班级公告、日推/周推（题/歌/鸡汤）、生日提醒、活动预告 |
| 📖 班级日志 | 多人楼层共创，按主题续写班级故事，支持封楼/重开 |
| 💬 讨论区 | 话题讨论，标签分类，评论与回复 |
| 🎪 活动广场 | 约饭/打球/跑步等活动组织，报名参与 |
| 🌳 树洞 | 匿名发布，安全倾诉 |
| 🎂 生日墙 | 生日日历，送出祝福 |
| 🏫 班级文化 | 班名/班徽/班旗/班训展示 |
| 👤 个人主页 | 自我介绍、标签、时间轴、数据统计 |
| 🔧 管理面板 | 内容审核、用户管理、邀请码管理（分角色权限） |

---

## 技术栈

### 客户端（Flutter）
- **框架**：Flutter 3.x · Dart 3
- **状态管理**：flutter_riverpod 2.x
- **路由**：GoRouter（StatefulShellRoute 底部导航）
- **网络**：Dio + 自动 JWT 刷新拦截器
- **UI**：Material 3，深靛蓝主色 `#4B5EFC`，渐变 + 圆角卡片 + flutter_animate 微动效

### 服务端（NestJS）
- **框架**：NestJS 10 + Fastify
- **ORM**：Prisma 5 + MySQL 8.0
- **缓存**：Redis 7（JWT 黑名单 / 刷新令牌）
- **文件存储**：MinIO（自托管对象存储）
- **消息队列**：BullMQ（基于 Redis）
- **认证**：JWT RS256，access token 2h + refresh token 7d
- **运维**：PM2 + Nginx + Linux

### Monorepo
```
pnpm workspaces
├── apps/
│   ├── flutter/        # Flutter App
│   ├── server/         # NestJS 后端
│   └── mini/           # Taro 小程序（预留）
└── packages/
    └── shared-types/   # 前后端共享类型
```

---

## 权限体系

```
SUPER_ADMIN > ADMIN_L2 > ADMIN_L1 > CLASS_OFFICER > MEMBER
```

| 角色 | 权限 |
|------|------|
| MEMBER | 发布内容（待审核）、查看已发布内容 |
| CLASS_OFFICER | 直接发布、班级文化管理、发公告 |
| ADMIN_L1 | 内容审核、删除内容、查看审核日志 |
| ADMIN_L2 | 用户管理（审批/角色/封禁）、查看树洞真实作者 |
| SUPER_ADMIN | 系统配置、邀请码管理、所有权限 |

---

## 快速开始

### 环境要求

- Node.js 20+，pnpm 9+
- Flutter 3.16+，Dart 3.2+
- MySQL 8.0，Redis 7.x
- MinIO（可选，文件上传功能需要）

### 1. 克隆 & 安装依赖

```bash
git clone https://github.com/your-username/yingcai-echo.git
cd yingcai-echo
pnpm install
```

### 2. 配置服务端环境变量

```bash
cp apps/server/.env.example apps/server/.env
# 编辑 .env，填入数据库、Redis、JWT 密钥等配置
```

`.env` 关键字段：

```env
DATABASE_URL="mysql://user:password@localhost:3306/yingcai_echo"
REDIS_URL="redis://localhost:6379"
JWT_SECRET="your-secret-key"
MINIO_ENDPOINT="localhost"
MINIO_PORT=9000
MINIO_ACCESS_KEY="minioadmin"
MINIO_SECRET_KEY="minioadmin"
```

### 3. 初始化数据库

```bash
cd apps/server

# 生成 Prisma Client
npx prisma generate

# 同步数据库结构（开发环境）
npx prisma db push

# 或使用迁移（生产环境）
npx prisma migrate deploy
```

### 4. 启动服务端

```bash
# 开发模式（热重载）
cd apps/server
npm run dev

# 生产模式
npm run build
pm2 start ecosystem.config.js --env production
```

### 5. 运行 Flutter App

```bash
cd apps/flutter
flutter pub get
flutter run
```

---

## 部署（服务器）

```bash
# 拉取最新代码
git pull

# 安装依赖
pnpm install --frozen-lockfile

# 重新生成 Prisma Client
cd apps/server
npx prisma generate

# 执行数据库迁移
npx prisma migrate deploy

# 编译
npm run build

# 重启服务
pm2 restart yingcai-server
pm2 logs yingcai-server --lines 30
```

---

## API 文档

服务端默认监听 `3000` 端口，全局路由前缀 `/api/v1`。

主要路由组：

| 前缀 | 说明 |
|------|------|
| `/api/v1/auth` | 注册、登录、刷新 Token |
| `/api/v1/home` | 公告、日推 |
| `/api/v1/diaries` | 班级日志 |
| `/api/v1/diary-floors` | 日志楼层 |
| `/api/v1/discussions` | 讨论区 |
| `/api/v1/activities` | 活动广场 |
| `/api/v1/tree-holes` | 树洞 |
| `/api/v1/birthdays` | 生日墙 |
| `/api/v1/interactions` | 评论、点赞 |
| `/api/v1/users` | 用户管理 |
| `/api/v1/invite-codes` | 邀请码管理 |
| `/api/v1/admin` | 管理面板 |

---

## 项目结构

```
apps/flutter/lib/
├── core/
│   ├── network/        # Dio 封装、API Service
│   ├── router/         # GoRouter 路由配置
│   └── theme/          # 设计系统（颜色、字体）
├── features/           # 功能模块（Feature-first）
│   ├── auth/
│   ├── home/
│   ├── diary/
│   ├── discussion/
│   ├── activity/
│   ├── tree_hole/
│   ├── birthday/
│   ├── culture/
│   ├── profile/
│   └── admin/
└── shared/
    ├── models/         # 数据模型
    ├── providers/      # 全局 Riverpod Providers
    └── widgets/        # 公共组件

apps/server/src/
├── common/             # Guards、Decorators、DTO 工具
├── modules/            # 业务模块
│   ├── auth/
│   ├── home/
│   ├── diary/
│   ├── discussion/
│   ├── activity/
│   ├── interaction/    # 评论、点赞
│   ├── users/
│   └── ...
└── prisma/             # Prisma Service
```

---

## 作者

**streetartist**
电子科技大学 · UESTC

---

## License

MIT
