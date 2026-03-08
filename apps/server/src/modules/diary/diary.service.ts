import {
  BadRequestException,
  ForbiddenException,
  Injectable,
  NotFoundException,
} from '@nestjs/common'
import { ContentStatus, Role } from '@prisma/client'
import { PrismaService } from '../../prisma/prisma.service'
import { paginate, toPaginatedResult } from '../../common/dto/pagination.dto'
import { CreateDiaryDto, DiaryQueryDto, RejectDto, UpdateDiaryDto } from './dto/diary.dto'

@Injectable()
export class DiaryService {
  constructor(private prisma: PrismaService) {}

  async create(userId: number, role: Role, dto: CreateDiaryDto) {
    const canPublishDirectly = this.canSkipReview(role)

    const diary = await this.prisma.classDiary.create({
      data: {
        creatorId: userId,
        title: dto.title,
        description: dto.description,
        coverImage: dto.coverImage,
        tags: dto.tags ? JSON.stringify(dto.tags) : null,
        approvalStatus: canPublishDirectly ? ContentStatus.PUBLISHED : ContentStatus.PENDING_REVIEW,
        publishedAt: canPublishDirectly ? new Date() : null,
      },
    })

    return this.formatDiary(diary, userId)
  }

  async findAll(userId: number, query: DiaryQueryDto) {
    const { page, pageSize, keyword, tag, openOnly } = query
    const { skip, take } = paginate(page, pageSize)

    const where = {
      approvalStatus: ContentStatus.PUBLISHED,
      deletedAt: null,
      ...(openOnly ? { status: 'OPEN' as const } : {}),
      ...(keyword ? { title: { contains: keyword } } : {}),
      ...(tag ? { tags: { contains: tag } } : {}),
    }

    const [items, total] = await Promise.all([
      this.prisma.classDiary.findMany({
        where,
        skip,
        take,
        orderBy: { updatedAt: 'desc' },
        include: {
          creator: { select: { id: true, nickname: true, avatarUrl: true, role: true } },
          _count: { select: { floors: { where: { status: ContentStatus.PUBLISHED } } } },
        },
      }),
      this.prisma.classDiary.count({ where }),
    ])

    const formatted = items.map((d) => this.formatDiaryList(d, userId))
    return toPaginatedResult(formatted, total, page, pageSize)
  }

  async findOne(id: number, userId: number) {
    const diary = await this.prisma.classDiary.findFirst({
      where: { id, approvalStatus: ContentStatus.PUBLISHED, deletedAt: null },
      include: {
        creator: { select: { id: true, nickname: true, avatarUrl: true, role: true } },
        floors: {
          where: { status: ContentStatus.PUBLISHED, deletedAt: null },
          orderBy: { floorNumber: 'asc' },
          include: {
            author: { select: { id: true, nickname: true, avatarUrl: true, role: true } },
            _count: { select: { likes: true } },
          },
        },
      },
    })

    if (!diary) throw new NotFoundException('日志不存在')

    // 增加阅读量
    await this.prisma.classDiary.update({ where: { id }, data: { viewCount: { increment: 1 } } })

    // 查询当前用户点赞情况
    const floorIds = diary.floors.map((f) => f.id)
    const userLikes = await this.prisma.like.findMany({
      where: { userId, targetType: 'FLOOR', floorId: { in: floorIds } },
      select: { floorId: true },
    })
    const likedFloorIds = new Set(userLikes.map((l) => l.floorId))

    return {
      ...this.formatDiaryList(diary, userId),
      floors: diary.floors.map((f) => ({
        id: f.id,
        diaryId: f.diaryId,
        floorNumber: f.floorNumber,
        author: f.author,
        content: f.content,
        imageUrls: f.imageUrls ? (JSON.parse(f.imageUrls) as string[]) : [],
        likeCount: f._count.likes,
        isLiked: likedFloorIds.has(f.id),
        publishedAt: f.publishedAt,
        createdAt: f.createdAt,
      })),
    }
  }

  async update(id: number, userId: number, role: Role, dto: UpdateDiaryDto) {
    const diary = await this.prisma.classDiary.findFirst({
      where: { id, deletedAt: null },
    })
    if (!diary) throw new NotFoundException('日志不存在')

    if (diary.creatorId !== userId && !this.isAdmin(role)) {
      throw new ForbiddenException('只有创建者或管理员可以编辑')
    }

    return this.prisma.classDiary.update({
      where: { id },
      data: {
        ...(dto.title && { title: dto.title }),
        ...(dto.description !== undefined && { description: dto.description }),
        ...(dto.coverImage !== undefined && { coverImage: dto.coverImage }),
        ...(dto.tags && { tags: JSON.stringify(dto.tags) }),
      },
    })
  }

  async closeDiary(id: number, userId: number, role: Role) {
    const diary = await this.getExistingDiary(id)
    if (!this.canManageDiary(diary.creatorId, userId, role)) {
      throw new ForbiddenException('权限不足')
    }
    if (diary.status === 'CLOSED') throw new BadRequestException('日志已封楼')

    return this.prisma.classDiary.update({ where: { id }, data: { status: 'CLOSED' } })
  }

  async reopenDiary(id: number, userId: number, role: Role) {
    const diary = await this.getExistingDiary(id)
    if (!this.canManageDiary(diary.creatorId, userId, role)) {
      throw new ForbiddenException('权限不足')
    }
    return this.prisma.classDiary.update({ where: { id }, data: { status: 'OPEN' } })
  }

  async remove(id: number, userId: number, role: Role) {
    const diary = await this.getExistingDiary(id)
    if (diary.creatorId !== userId && !this.isAdmin(role)) {
      throw new ForbiddenException('只有创建者或管理员可以删除')
    }
    await this.writeAuditLog(userId, 'DELETE_CONTENT', 'DIARY', id)
    return this.prisma.classDiary.update({ where: { id }, data: { deletedAt: new Date() } })
  }

  // ─── 审核相关 ──────────────────────────────────────────────

  async findPending(query: DiaryQueryDto) {
    const { page, pageSize } = query
    const { skip, take } = paginate(page, pageSize)

    const where = { approvalStatus: ContentStatus.PENDING_REVIEW, deletedAt: null }
    const [items, total] = await Promise.all([
      this.prisma.classDiary.findMany({
        where,
        skip,
        take,
        orderBy: { createdAt: 'asc' },
        include: { creator: { select: { id: true, nickname: true, avatarUrl: true, role: true } } },
      }),
      this.prisma.classDiary.count({ where }),
    ])

    return toPaginatedResult(items, total, page, pageSize)
  }

  async approve(id: number, operatorId: number) {
    const diary = await this.getExistingDiary(id)
    if (diary.approvalStatus !== 'PENDING_REVIEW') {
      throw new BadRequestException('该日志不处于待审核状态')
    }

    const updated = await this.prisma.classDiary.update({
      where: { id },
      data: { approvalStatus: ContentStatus.PUBLISHED, publishedAt: new Date() },
    })

    await this.writeAuditLog(operatorId, 'APPROVE_CONTENT', 'DIARY', id)
    return updated
  }

  async reject(id: number, operatorId: number, dto: RejectDto) {
    const diary = await this.getExistingDiary(id)
    if (diary.approvalStatus !== 'PENDING_REVIEW') {
      throw new BadRequestException('该日志不处于待审核状态')
    }

    const updated = await this.prisma.classDiary.update({
      where: { id },
      data: { approvalStatus: ContentStatus.REJECTED },
    })

    await this.writeAuditLog(operatorId, 'REJECT_CONTENT', 'DIARY', id, dto.reason)
    return updated
  }

  // ─── 私有方法 ──────────────────────────────────────────────

  private async getExistingDiary(id: number) {
    const diary = await this.prisma.classDiary.findFirst({ where: { id, deletedAt: null } })
    if (!diary) throw new NotFoundException('日志不存在')
    return diary
  }

  private canSkipReview(role: Role) {
    const roles: Role[] = [Role.CLASS_OFFICER, Role.ADMIN_L1, Role.ADMIN_L2, Role.SUPER_ADMIN]
    return roles.includes(role)
  }

  private isAdmin(role: Role) {
    const roles: Role[] = [Role.ADMIN_L1, Role.ADMIN_L2, Role.SUPER_ADMIN]
    return roles.includes(role)
  }

  private canManageDiary(creatorId: number, userId: number, role: Role) {
    return creatorId === userId || this.canSkipReview(role)
  }

  private async writeAuditLog(
    operatorId: number,
    action: string,
    targetType: string,
    targetId: number,
    reason?: string,
  ) {
    await this.prisma.auditLog.create({
      data: { operatorId, action, targetType, targetId, reason: reason ?? null },
    })
  }

  // eslint-disable-next-line @typescript-eslint/no-explicit-any
  private formatDiary(diary: any, _userId: number) {
    return {
      ...diary,
      tags: diary.tags ? (JSON.parse(diary.tags) as string[]) : [],
    }
  }

  // eslint-disable-next-line @typescript-eslint/no-explicit-any
  private formatDiaryList(diary: any, _userId: number) {
    return {
      id: diary.id,
      title: diary.title,
      description: diary.description,
      coverImage: diary.coverImage,
      tags: diary.tags ? (JSON.parse(diary.tags) as string[]) : [],
      status: diary.status,
      floorCount: diary.floorCount,
      viewCount: diary.viewCount,
      creator: diary.creator,
      createdAt: diary.createdAt,
      updatedAt: diary.updatedAt,
    }
  }
}
