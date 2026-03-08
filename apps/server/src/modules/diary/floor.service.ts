import {
  BadRequestException,
  ForbiddenException,
  Injectable,
  NotFoundException,
} from '@nestjs/common'
import { ContentStatus, Role } from '@prisma/client'
import { PrismaService } from '../../prisma/prisma.service'
import { paginate, toPaginatedResult } from '../../common/dto/pagination.dto'
import { CreateFloorDto, FloorQueryDto, RejectFloorDto, UpdateFloorDto } from './dto/floor.dto'

@Injectable()
export class FloorService {
  constructor(private prisma: PrismaService) {}

  async addFloor(diaryId: number, userId: number, role: Role, dto: CreateFloorDto) {
    const diary = await this.prisma.classDiary.findFirst({
      where: { id: diaryId, approvalStatus: ContentStatus.PUBLISHED, deletedAt: null },
    })
    if (!diary) throw new NotFoundException('日志主题不存在')
    if (diary.status === 'CLOSED') throw new BadRequestException('该日志已封楼，无法继续添加')

    const canPublishDirectly = this.canSkipReview(role)

    const floor = await this.prisma.$transaction(async (tx) => {
      if (canPublishDirectly) {
        // 直接发布：在事务内获取最新楼数并分配楼号
        const latest = await tx.classDiary.findUnique({
          where: { id: diaryId },
          select: { floorCount: true },
        })
        const nextFloor = (latest?.floorCount ?? 0) + 1

        const newFloor = await tx.diaryFloor.create({
          data: {
            diaryId,
            authorId: userId,
            floorNumber: nextFloor,
            content: dto.content,
            imageUrls: dto.imageUrls ? JSON.stringify(dto.imageUrls) : null,
            status: ContentStatus.PUBLISHED,
            publishedAt: new Date(),
          },
        })

        await tx.classDiary.update({
          where: { id: diaryId },
          data: { floorCount: nextFloor },
        })

        return newFloor
      } else {
        // 待审核：楼号暂不分配（null），审核通过后赋值
        return tx.diaryFloor.create({
          data: {
            diaryId,
            authorId: userId,
            floorNumber: undefined, // PENDING 时不分配楼号，Prisma 会用 null
            content: dto.content,
            imageUrls: dto.imageUrls ? JSON.stringify(dto.imageUrls) : null,
            status: ContentStatus.PENDING_REVIEW,
          },
        })
      }
    })

    return floor
  }

  async findFloors(diaryId: number, userId: number, query: FloorQueryDto) {
    const { page, pageSize } = query
    const { skip, take } = paginate(page, pageSize)

    const where = {
      diaryId,
      status: ContentStatus.PUBLISHED,
      deletedAt: null,
    }

    const [items, total] = await Promise.all([
      this.prisma.diaryFloor.findMany({
        where,
        skip,
        take,
        orderBy: { floorNumber: 'asc' },
        include: {
          author: { select: { id: true, nickname: true, avatarUrl: true, role: true } },
          _count: { select: { likes: true } },
        },
      }),
      this.prisma.diaryFloor.count({ where }),
    ])

    // 查询当前用户点赞情况
    const floorIds = items.map((f) => f.id)
    const userLikes = await this.prisma.like.findMany({
      where: { userId, targetType: 'FLOOR', floorId: { in: floorIds } },
      select: { floorId: true },
    })
    const likedSet = new Set(userLikes.map((l) => l.floorId))

    const formatted = items.map((f) => ({
      id: f.id,
      diaryId: f.diaryId,
      floorNumber: f.floorNumber,
      author: f.author,
      content: f.content,
      imageUrls: f.imageUrls ? (JSON.parse(f.imageUrls) as string[]) : [],
      likeCount: f._count.likes,
      isLiked: likedSet.has(f.id),
      publishedAt: f.publishedAt,
      createdAt: f.createdAt,
    }))

    return toPaginatedResult(formatted, total, page, pageSize)
  }

  async updateFloor(floorId: number, userId: number, role: Role, dto: UpdateFloorDto) {
    const floor = await this.getExistingFloor(floorId)

    if (floor.authorId !== userId && !this.isAdmin(role)) {
      throw new ForbiddenException('只有作者或管理员可以编辑')
    }
    if (floor.status === ContentStatus.PUBLISHED) {
      throw new BadRequestException('已发布的楼层不可编辑')
    }

    return this.prisma.diaryFloor.update({
      where: { id: floorId },
      data: {
        ...(dto.content && { content: dto.content }),
        ...(dto.imageUrls && { imageUrls: JSON.stringify(dto.imageUrls) }),
      },
    })
  }

  async deleteFloor(floorId: number, userId: number, role: Role) {
    const floor = await this.getExistingFloor(floorId)
    if (floor.authorId !== userId && !this.isAdmin(role)) {
      throw new ForbiddenException('只有作者或管理员可以删除')
    }
    await this.writeAuditLog(userId, 'DELETE_CONTENT', 'FLOOR', floorId)
    return this.prisma.diaryFloor.update({
      where: { id: floorId },
      data: { deletedAt: new Date() },
    })
  }

  // ─── 审核相关 ──────────────────────────────────────────────

  async findPendingFloors(query: FloorQueryDto) {
    const { page, pageSize } = query
    const { skip, take } = paginate(page, pageSize)

    const where = { status: ContentStatus.PENDING_REVIEW, deletedAt: null }
    const [items, total] = await Promise.all([
      this.prisma.diaryFloor.findMany({
        where,
        skip,
        take,
        orderBy: { createdAt: 'asc' },
        include: {
          author: { select: { id: true, nickname: true, avatarUrl: true, role: true } },
          diary: { select: { id: true, title: true } },
        },
      }),
      this.prisma.diaryFloor.count({ where }),
    ])

    return toPaginatedResult(items, total, page, pageSize)
  }

  async approveFloor(floorId: number, operatorId: number) {
    const floor = await this.getExistingFloor(floorId)
    if (floor.status !== ContentStatus.PENDING_REVIEW) {
      throw new BadRequestException('该楼层不处于待审核状态')
    }

    // 事务内分配楼号（防并发冲突）
    const result = await this.prisma.$transaction(async (tx) => {
      const diary = await tx.classDiary.findUnique({
        where: { id: floor.diaryId },
        select: { floorCount: true, status: true },
      })

      if (!diary) throw new NotFoundException('关联日志不存在')
      if (diary.status === 'CLOSED') throw new BadRequestException('日志已封楼')

      const nextFloor = diary.floorCount + 1

      const updatedFloor = await tx.diaryFloor.update({
        where: { id: floorId },
        data: {
          status: ContentStatus.PUBLISHED,
          floorNumber: nextFloor,
          publishedAt: new Date(),
        },
      })

      await tx.classDiary.update({
        where: { id: floor.diaryId },
        data: { floorCount: nextFloor },
      })

      return updatedFloor
    })

    await this.writeAuditLog(operatorId, 'APPROVE_CONTENT', 'FLOOR', floorId)
    return result
  }

  async rejectFloor(floorId: number, operatorId: number, dto: RejectFloorDto) {
    const floor = await this.getExistingFloor(floorId)
    if (floor.status !== ContentStatus.PENDING_REVIEW) {
      throw new BadRequestException('该楼层不处于待审核状态')
    }

    const updated = await this.prisma.diaryFloor.update({
      where: { id: floorId },
      data: { status: ContentStatus.REJECTED },
    })

    await this.writeAuditLog(operatorId, 'REJECT_CONTENT', 'FLOOR', floorId, dto.reason)
    return updated
  }

  // ─── 私有方法 ──────────────────────────────────────────────

  private async getExistingFloor(id: number) {
    const floor = await this.prisma.diaryFloor.findFirst({ where: { id, deletedAt: null } })
    if (!floor) throw new NotFoundException('楼层不存在')
    return floor
  }

  private canSkipReview(role: Role) {
    const roles: Role[] = [Role.CLASS_OFFICER, Role.ADMIN_L1, Role.ADMIN_L2, Role.SUPER_ADMIN]
    return roles.includes(role)
  }

  private isAdmin(role: Role) {
    const roles: Role[] = [Role.ADMIN_L1, Role.ADMIN_L2, Role.SUPER_ADMIN]
    return roles.includes(role)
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
}
