import { ForbiddenException, Injectable, NotFoundException } from '@nestjs/common'
import { ContentStatus, Role } from '@prisma/client'
import { PrismaService } from '../../prisma/prisma.service'
import { CreateDiscussionDto, DiscussionQueryDto } from './dto/discussion.dto'
import { paginate, toPaginatedResult } from '../../common/dto/pagination.dto'

@Injectable()
export class DiscussionService {
  constructor(private prisma: PrismaService) {}

  async create(userId: number, role: Role, dto: CreateDiscussionDto) {
    const canSkipReview = this.canSkipReview(role)
    const discussion = await this.prisma.discussion.create({
      data: {
        authorId: userId,
        title: dto.title,
        content: dto.content,
        tags: dto.tags ? JSON.stringify(dto.tags) : null,
        status: canSkipReview ? ContentStatus.PUBLISHED : ContentStatus.PENDING_REVIEW,
        publishedAt: canSkipReview ? new Date() : null,
      },
    })
    return { id: discussion.id, status: discussion.status }
  }

  async findAll(userId: number, query: DiscussionQueryDto) {
    const { page = 1, pageSize = 20, keyword, tag } = query
    const { skip, take } = paginate(page, pageSize)

    const where = {
      status: ContentStatus.PUBLISHED,
      deletedAt: null,
      ...(keyword ? { OR: [{ title: { contains: keyword } }, { content: { contains: keyword } }] } : {}),
      ...(tag ? { tags: { contains: tag } } : {}),
    }

    const [items, total] = await Promise.all([
      this.prisma.discussion.findMany({
        where,
        skip,
        take,
        orderBy: [{ isPinned: 'desc' }, { createdAt: 'desc' }],
        include: {
          author: { select: { id: true, nickname: true, avatarUrl: true, role: true } },
          _count: { select: { comments: true, likes: true } },
        },
      }),
      this.prisma.discussion.count({ where }),
    ])

    const ids = items.map((d) => d.id)
    const userLikes = await this.prisma.like.findMany({
      where: { userId, targetType: 'DISCUSSION', discussionId: { in: ids } },
      select: { discussionId: true },
    })
    const likedIds = new Set(userLikes.map((l) => l.discussionId))

    return toPaginatedResult(items.map((d) => this.format(d, likedIds)), total, page, pageSize)
  }

  async findOne(id: number, userId: number) {
    const d = await this.prisma.discussion.findFirst({
      where: { id, status: ContentStatus.PUBLISHED, deletedAt: null },
      include: {
        author: { select: { id: true, nickname: true, avatarUrl: true, role: true } },
        _count: { select: { comments: true, likes: true } },
      },
    })
    if (!d) throw new NotFoundException('帖子不存在')
    await this.prisma.discussion.update({ where: { id }, data: { viewCount: { increment: 1 } } })
    const liked = await this.prisma.like.findFirst({
      where: { userId, targetType: 'DISCUSSION', discussionId: id },
    })
    return this.format(d, new Set(liked ? [id] : []))
  }

  async findPending(query: DiscussionQueryDto) {
    const { page = 1, pageSize = 20 } = query
    const { skip, take } = paginate(page, pageSize)
    const where = { status: ContentStatus.PENDING_REVIEW, deletedAt: null }
    const [items, total] = await Promise.all([
      this.prisma.discussion.findMany({
        where, skip, take, orderBy: { createdAt: 'asc' },
        include: { author: { select: { id: true, nickname: true, avatarUrl: true, role: true } } },
      }),
      this.prisma.discussion.count({ where }),
    ])
    return toPaginatedResult(items, total, page, pageSize)
  }

  async approve(id: number, operatorId: number) {
    const d = await this.getExisting(id)
    if (d.status !== 'PENDING_REVIEW') throw new ForbiddenException('状态错误')
    const updated = await this.prisma.discussion.update({
      where: { id },
      data: { status: ContentStatus.PUBLISHED, publishedAt: new Date() },
    })
    await this.writeAuditLog(operatorId, 'APPROVE_CONTENT', 'DISCUSSION', id)
    return updated
  }

  async reject(id: number, operatorId: number, reason?: string) {
    const d = await this.getExisting(id)
    if (d.status !== 'PENDING_REVIEW') throw new ForbiddenException('状态错误')
    const updated = await this.prisma.discussion.update({
      where: { id }, data: { status: ContentStatus.REJECTED },
    })
    await this.writeAuditLog(operatorId, 'REJECT_CONTENT', 'DISCUSSION', id, reason)
    return updated
  }

  async pin(id: number, operatorId: number, pin: boolean) {
    await this.getExisting(id)
    const updated = await this.prisma.discussion.update({ where: { id }, data: { isPinned: pin } })
    await this.writeAuditLog(operatorId, pin ? 'PIN_CONTENT' : 'UNPIN_CONTENT', 'DISCUSSION', id)
    return updated
  }

  async remove(id: number, userId: number, role: Role) {
    const d = await this.getExisting(id)
    if (d.authorId !== userId && !this.isAdmin(role)) {
      throw new ForbiddenException('只有作者或管理员可以删除')
    }
    const updated = await this.prisma.discussion.update({ where: { id }, data: { deletedAt: new Date() } })
    await this.writeAuditLog(userId, 'DELETE_CONTENT', 'DISCUSSION', id)
    return updated
  }

  // ─── 私有 ──────────────────────────────────────────────────

  private async getExisting(id: number) {
    const d = await this.prisma.discussion.findFirst({ where: { id, deletedAt: null } })
    if (!d) throw new NotFoundException('帖子不存在')
    return d
  }

  // eslint-disable-next-line @typescript-eslint/no-explicit-any
  private format(d: any, likedIds: Set<number | null>) {
    return {
      id: d.id,
      title: d.title,
      content: d.content,
      tags: d.tags ? JSON.parse(d.tags) : [],
      author: d.author,
      viewCount: d.viewCount,
      likeCount: d._count?.likes ?? 0,
      isLiked: likedIds.has(d.id),
      commentCount: d._count?.comments ?? 0,
      isPinned: d.isPinned,
      createdAt: d.createdAt,
    }
  }

  private canSkipReview(role: Role) {
    const roles: Role[] = [Role.CLASS_OFFICER, Role.ADMIN_L1, Role.ADMIN_L2, Role.SUPER_ADMIN]
    return roles.includes(role)
  }

  private isAdmin(role: Role) {
    const roles: Role[] = [Role.ADMIN_L1, Role.ADMIN_L2, Role.SUPER_ADMIN]
    return roles.includes(role)
  }

  private async writeAuditLog(operatorId: number, action: string, targetType: string, targetId: number, reason?: string) {
    await this.prisma.auditLog.create({
      data: { operatorId, action, targetType, targetId, reason: reason ?? null },
    })
  }
}
