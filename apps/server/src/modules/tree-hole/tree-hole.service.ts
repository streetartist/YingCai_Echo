import { ForbiddenException, Injectable, NotFoundException } from '@nestjs/common'
import { ContentStatus, Role } from '@prisma/client'
import { PrismaService } from '../../prisma/prisma.service'
import { CreateTreeHoleDto, TreeHoleQueryDto } from './dto/tree-hole.dto'
import { paginate, toPaginatedResult } from '../../common/dto/pagination.dto'

const ANONYMOUS_USER = { id: 0, nickname: '匿名用户', avatarUrl: null, role: 'MEMBER' }

@Injectable()
export class TreeHoleService {
  constructor(private prisma: PrismaService) {}

  async create(userId: number, role: Role, dto: CreateTreeHoleDto) {
    const canSkipReview = this.canSkipReview(role)
    const post = await this.prisma.treeHolePost.create({
      data: {
        authorId: userId,
        content: dto.content,
        isAnonymous: dto.isAnonymous ?? true,
        status: canSkipReview ? ContentStatus.PUBLISHED : ContentStatus.PENDING_REVIEW,
      },
    })
    return { id: post.id, status: post.status }
  }

  async findAll(userId: number, query: TreeHoleQueryDto) {
    const { page = 1, pageSize = 20 } = query
    const { skip, take } = paginate(page, pageSize)

    const where = { status: ContentStatus.PUBLISHED, deletedAt: null }
    const [items, total] = await Promise.all([
      this.prisma.treeHolePost.findMany({
        where,
        skip,
        take,
        orderBy: { createdAt: 'desc' },
        include: {
          author: { select: { id: true, nickname: true, avatarUrl: true, role: true } },
          _count: { select: { comments: true, likes: true } },
        },
      }),
      this.prisma.treeHolePost.count({ where }),
    ])

    const postIds = items.map((p) => p.id)
    const userLikes = await this.prisma.like.findMany({
      where: { userId, targetType: 'TREE_HOLE', treeHoleId: { in: postIds } },
      select: { treeHoleId: true },
    })
    const likedIds = new Set(userLikes.map((l) => l.treeHoleId))

    const formatted = items.map((p) => this.formatPost(p, likedIds, userId))
    return toPaginatedResult(formatted, total, page, pageSize)
  }

  async findOne(id: number, userId: number) {
    const post = await this.prisma.treeHolePost.findFirst({
      where: { id, status: ContentStatus.PUBLISHED, deletedAt: null },
      include: {
        author: { select: { id: true, nickname: true, avatarUrl: true, role: true } },
        _count: { select: { comments: true, likes: true } },
      },
    })
    if (!post) throw new NotFoundException('帖子不存在')

    await this.prisma.treeHolePost.update({ where: { id }, data: { viewCount: { increment: 1 } } })

    const liked = await this.prisma.like.findFirst({
      where: { userId, targetType: 'TREE_HOLE', treeHoleId: id },
    })

    return this.formatPost(post, new Set(liked ? [id] : []), userId)
  }

  // ADMIN_L2+ 查看真实作者
  async revealAuthor(id: number, operatorId: number) {
    const post = await this.prisma.treeHolePost.findFirst({
      where: { id, deletedAt: null },
      include: { author: { select: { id: true, nickname: true, avatarUrl: true, role: true } } },
    })
    if (!post) throw new NotFoundException('帖子不存在')

    await this.prisma.auditLog.create({
      data: { operatorId, action: 'REVEAL_AUTHOR', targetType: 'TREE_HOLE', targetId: id },
    })

    return { author: post.author }
  }

  async findPending(query: TreeHoleQueryDto) {
    const { page = 1, pageSize = 20 } = query
    const { skip, take } = paginate(page, pageSize)

    const where = { status: ContentStatus.PENDING_REVIEW, deletedAt: null }
    const [items, total] = await Promise.all([
      this.prisma.treeHolePost.findMany({
        where,
        skip,
        take,
        orderBy: { createdAt: 'asc' },
        include: { author: { select: { id: true, nickname: true, avatarUrl: true, role: true } } },
      }),
      this.prisma.treeHolePost.count({ where }),
    ])

    return toPaginatedResult(items, total, page, pageSize)
  }

  async approve(id: number, operatorId: number) {
    const post = await this.getExisting(id)
    if (post.status !== 'PENDING_REVIEW') throw new ForbiddenException('状态错误')

    const updated = await this.prisma.treeHolePost.update({
      where: { id },
      data: { status: ContentStatus.PUBLISHED },
    })

    await this.writeAuditLog(operatorId, 'APPROVE_CONTENT', 'TREE_HOLE', id)
    return updated
  }

  async reject(id: number, operatorId: number, reason?: string) {
    const post = await this.getExisting(id)
    if (post.status !== 'PENDING_REVIEW') throw new ForbiddenException('状态错误')

    const updated = await this.prisma.treeHolePost.update({
      where: { id },
      data: { status: ContentStatus.REJECTED },
    })

    await this.writeAuditLog(operatorId, 'REJECT_CONTENT', 'TREE_HOLE', id, reason)
    return updated
  }

  async remove(id: number, userId: number, role: Role) {
    const post = await this.getExisting(id)
    if (post.authorId !== userId && !this.isAdmin(role)) {
      throw new ForbiddenException('只有作者或管理员可以删除')
    }
    const updated = await this.prisma.treeHolePost.update({
      where: { id },
      data: { deletedAt: new Date() },
    })
    await this.writeAuditLog(userId, 'DELETE_CONTENT', 'TREE_HOLE', id)
    return updated
  }

  // ─── 私有 ──────────────────────────────────────────────────

  private async getExisting(id: number) {
    const post = await this.prisma.treeHolePost.findFirst({ where: { id, deletedAt: null } })
    if (!post) throw new NotFoundException('帖子不存在')
    return post
  }

  // eslint-disable-next-line @typescript-eslint/no-explicit-any
  private formatPost(post: any, likedIds: Set<number | null>, currentUserId: number) {
    return {
      id: post.id,
      isAnonymous: post.isAnonymous,
      author: post.isAnonymous ? ANONYMOUS_USER : post.author,
      content: post.content,
      likeCount: post._count?.likes ?? 0,
      isLiked: likedIds.has(post.id),
      commentCount: post._count?.comments ?? 0,
      isOwner: post.authorId === currentUserId,
      createdAt: post.createdAt,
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
