import { BadRequestException, ForbiddenException, Injectable, NotFoundException } from '@nestjs/common'
import { ActivityStatus, ContentStatus, Role } from '@prisma/client'
import { PrismaService } from '../../prisma/prisma.service'
import { CreateActivityDto, ActivityQueryDto } from './dto/activity.dto'
import { paginate, toPaginatedResult } from '../../common/dto/pagination.dto'

@Injectable()
export class ActivityService {
  constructor(private prisma: PrismaService) {}

  async create(userId: number, _role: Role, dto: CreateActivityDto) {
    // 活动直接发布，无需审核
    const activity = await this.prisma.activity.create({
      data: {
        organizerId: userId,
        title: dto.title,
        description: dto.description,
        coverImage: dto.coverImage,
        type: dto.type,
        location: dto.location,
        startTime: new Date(dto.startTime),
        endTime: dto.endTime ? new Date(dto.endTime) : null,
        maxParticipants: dto.maxParticipants,
        approvalStatus: ContentStatus.PUBLISHED,
      },
    })
    return { id: activity.id, status: activity.approvalStatus }
  }

  async findAll(userId: number, query: ActivityQueryDto) {
    const { page = 1, pageSize = 20, type, status } = query
    const { skip, take } = paginate(page, pageSize)

    const where = {
      approvalStatus: ContentStatus.PUBLISHED,
      deletedAt: null,
      ...(type ? { type } : {}),
      ...(status ? { status: status as ActivityStatus } : {}),
    }

    const [items, total] = await Promise.all([
      this.prisma.activity.findMany({
        where,
        skip,
        take,
        orderBy: { startTime: 'asc' },
        include: {
          organizer: { select: { id: true, nickname: true, avatarUrl: true, role: true } },
          participants: { where: { status: 'JOINED', userId } },
          _count: { select: { participants: { where: { status: 'JOINED' } } } },
        },
      }),
      this.prisma.activity.count({ where }),
    ])

    return toPaginatedResult(items.map((a) => this.format(a, userId)), total, page, pageSize)
  }

  async findOne(id: number, userId: number) {
    const a = await this.prisma.activity.findFirst({
      where: { id, approvalStatus: ContentStatus.PUBLISHED, deletedAt: null },
      include: {
        organizer: { select: { id: true, nickname: true, avatarUrl: true, role: true } },
        participants: {
          where: { status: 'JOINED' },
          include: { user: { select: { id: true, nickname: true, avatarUrl: true, role: true } } },
        },
        _count: { select: { participants: { where: { status: 'JOINED' } } } },
      },
    })
    if (!a) throw new NotFoundException('活动不存在')
    return { ...this.format(a, userId), participants: a.participants.map((p) => p.user) }
  }

  async join(activityId: number, userId: number) {
    const a = await this.prisma.activity.findFirst({
      where: { id: activityId, approvalStatus: ContentStatus.PUBLISHED, deletedAt: null },
    })
    if (!a) throw new NotFoundException('活动不存在')
    if (a.status !== 'OPEN') throw new BadRequestException('活动不可报名')
    if (a.maxParticipants && a.currentCount >= a.maxParticipants) {
      throw new BadRequestException('活动已满员')
    }

    const existing = await this.prisma.activityParticipant.findUnique({
      where: { activityId_userId: { activityId, userId } },
    })

    if (existing) {
      if (existing.status === 'JOINED') throw new BadRequestException('已报名')
      // 重新报名
      await this.prisma.activityParticipant.update({
        where: { id: existing.id },
        data: { status: 'JOINED' },
      })
    } else {
      await this.prisma.activityParticipant.create({
        data: { activityId, userId },
      })
    }

    await this.prisma.activity.update({
      where: { id: activityId },
      data: { currentCount: { increment: 1 } },
    })

    // 满员自动关闭
    if (a.maxParticipants && a.currentCount + 1 >= a.maxParticipants) {
      await this.prisma.activity.update({ where: { id: activityId }, data: { status: ActivityStatus.FULL } })
    }

    return { joined: true }
  }

  async leave(activityId: number, userId: number) {
    const existing = await this.prisma.activityParticipant.findUnique({
      where: { activityId_userId: { activityId, userId } },
    })
    if (!existing || existing.status !== 'JOINED') throw new BadRequestException('未报名该活动')

    await this.prisma.activityParticipant.update({
      where: { id: existing.id },
      data: { status: 'CANCELLED' },
    })

    await this.prisma.activity.update({
      where: { id: activityId },
      data: {
        currentCount: { decrement: 1 },
        status: ActivityStatus.OPEN,
      },
    })

    return { joined: false }
  }

  async findPending(query: ActivityQueryDto) {
    const { page = 1, pageSize = 20 } = query
    const { skip, take } = paginate(page, pageSize)
    const where = { approvalStatus: ContentStatus.PENDING_REVIEW, deletedAt: null }
    const [items, total] = await Promise.all([
      this.prisma.activity.findMany({
        where, skip, take, orderBy: { createdAt: 'asc' },
        include: { organizer: { select: { id: true, nickname: true, avatarUrl: true, role: true } } },
      }),
      this.prisma.activity.count({ where }),
    ])
    return toPaginatedResult(items, total, page, pageSize)
  }

  async approve(id: number, operatorId: number) {
    const a = await this.getExisting(id)
    if (a.approvalStatus !== 'PENDING_REVIEW') throw new ForbiddenException('状态错误')
    const updated = await this.prisma.activity.update({
      where: { id }, data: { approvalStatus: ContentStatus.PUBLISHED },
    })
    await this.writeAuditLog(operatorId, 'APPROVE_CONTENT', 'ACTIVITY', id)
    return updated
  }

  async reject(id: number, operatorId: number, reason?: string) {
    const a = await this.getExisting(id)
    if (a.approvalStatus !== 'PENDING_REVIEW') throw new ForbiddenException('状态错误')
    const updated = await this.prisma.activity.update({
      where: { id }, data: { approvalStatus: ContentStatus.REJECTED },
    })
    await this.writeAuditLog(operatorId, 'REJECT_CONTENT', 'ACTIVITY', id, reason)
    return updated
  }

  async cancel(id: number, operatorId: number, role: Role) {
    const a = await this.getExisting(id)
    const isOrganizer = a.organizerId === operatorId
    const isOfficerOrHigher = this.isOfficerOrHigher(role)
    if (!isOrganizer && !isOfficerOrHigher) {
      throw new ForbiddenException('只有发起者或班委以上可以取消活动')
    }
    const updated = await this.prisma.activity.update({
      where: { id }, data: { status: ActivityStatus.CANCELLED },
    })
    await this.writeAuditLog(operatorId, 'CANCEL_ACTIVITY', 'ACTIVITY', id)
    return updated
  }

  async remove(id: number, userId: number, role: Role) {
    const a = await this.getExisting(id)
    if (a.organizerId !== userId && !this.isAdmin(role)) {
      throw new ForbiddenException('只有发起者或管理员可以删除')
    }
    const updated = await this.prisma.activity.update({
      where: { id },
      data: { deletedAt: new Date() },
    })
    await this.writeAuditLog(userId, 'DELETE_CONTENT', 'ACTIVITY', id)
    return updated
  }

  async getParticipants(id: number) {
    await this.getExisting(id)
    const participants = await this.prisma.activityParticipant.findMany({
      where: { activityId: id, status: 'JOINED' },
      include: { user: { select: { id: true, nickname: true, avatarUrl: true, role: true } } },
      orderBy: { joinedAt: 'asc' },
    })
    return participants.map((p) => p.user)
  }

  // ─── 私有 ──────────────────────────────────────────────────

  private async getExisting(id: number) {
    const a = await this.prisma.activity.findFirst({ where: { id, deletedAt: null } })
    if (!a) throw new NotFoundException('活动不存在')
    return a
  }

  private isAdmin(role: Role) {
    const roles: Role[] = [Role.ADMIN_L1, Role.ADMIN_L2, Role.SUPER_ADMIN]
    return roles.includes(role)
  }

  private isOfficerOrHigher(role: Role) {
    const roles: Role[] = [Role.CLASS_OFFICER, Role.ADMIN_L1, Role.ADMIN_L2, Role.SUPER_ADMIN]
    return roles.includes(role)
  }

  // eslint-disable-next-line @typescript-eslint/no-explicit-any
  private format(a: any, userId: number) {
    const isJoined = Array.isArray(a.participants)
      ? a.participants.some((p: { userId: number; status: string }) => p.userId === userId && p.status === 'JOINED')
      : false
    return {
      id: a.id,
      title: a.title,
      description: a.description,
      coverImage: a.coverImage,
      type: a.type,
      location: a.location,
      startTime: a.startTime,
      endTime: a.endTime,
      maxParticipants: a.maxParticipants,
      currentCount: a.currentCount,
      status: a.status,
      organizer: a.organizer,
      isJoined,
      createdAt: a.createdAt,
    }
  }

  private canSkipReview(role: Role) {
    const roles: Role[] = [Role.CLASS_OFFICER, Role.ADMIN_L1, Role.ADMIN_L2, Role.SUPER_ADMIN]
    return roles.includes(role)
  }

  private async writeAuditLog(operatorId: number, action: string, targetType: string, targetId: number, reason?: string) {
    await this.prisma.auditLog.create({
      data: { operatorId, action, targetType, targetId, reason: reason ?? null },
    })
  }
}
