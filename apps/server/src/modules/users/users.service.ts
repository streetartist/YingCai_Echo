import { ForbiddenException, Injectable, NotFoundException } from '@nestjs/common'
import { Role } from '@prisma/client'
import { PrismaService } from '../../prisma/prisma.service'
import { UpdateProfileDto, UserQueryDto } from './dto/user.dto'
import { paginate, toPaginatedResult } from '../../common/dto/pagination.dto'

const USER_SELECT = {
  id: true,
  nickname: true,
  avatarUrl: true,
  role: true,
  approvalStatus: true,
  isActive: true,
  createdAt: true,
}

@Injectable()
export class UsersService {
  constructor(private prisma: PrismaService) {}

  // 全员可见：所有已激活成员的基本信息
  async getMembers(query: UserQueryDto) {
    const { page = 1, pageSize = 20, keyword } = query
    const { skip, take } = paginate(page, pageSize)

    const where = {
      isActive: true,
      approvalStatus: 'APPROVED' as const,
      deletedAt: null,
      ...(keyword
        ? { OR: [{ nickname: { contains: keyword } }, { profile: { major: { contains: keyword } } }] }
        : {}),
    }

    const [items, total] = await Promise.all([
      this.prisma.user.findMany({
        where,
        skip,
        take,
        orderBy: { createdAt: 'asc' },
        select: {
          id: true,
          nickname: true,
          avatarUrl: true,
          role: true,
          createdAt: true,
          profile: { select: { major: true, bio: true, tags: true, hometown: true } },
        },
      }),
      this.prisma.user.count({ where }),
    ])

    const formatted = items.map((u) => ({
      ...u,
      profile: u.profile
        ? {
            major: u.profile.major,
            bio: u.profile.bio,
            hometown: u.profile.hometown,
            tags: u.profile.tags ? JSON.parse(u.profile.tags) : [],
          }
        : null,
    }))

    return toPaginatedResult(formatted, total, page, pageSize)
  }

  async getMe(userId: number) {
    const user = await this.prisma.user.findUnique({
      where: { id: userId },
      include: { profile: true },
    })
    if (!user) throw new NotFoundException('用户不存在')
    return this.formatUser(user)
  }

  async getProfile(targetId: number) {
    const user = await this.prisma.user.findFirst({
      where: { id: targetId, isActive: true, deletedAt: null },
      include: { profile: true },
    })
    if (!user) throw new NotFoundException('用户不存在')
    return this.formatUser(user)
  }

  async updateProfile(userId: number, dto: UpdateProfileDto) {
    const { nickname, avatarUrl, ...profileFields } = dto

    await this.prisma.$transaction(async (tx) => {
      if (nickname || avatarUrl) {
        await tx.user.update({
          where: { id: userId },
          data: {
            ...(nickname && { nickname }),
            ...(avatarUrl && { avatarUrl }),
          },
        })
      }

      const profileData = {
        ...(profileFields.realName !== undefined && { realName: profileFields.realName }),
        ...(profileFields.studentId !== undefined && { studentId: profileFields.studentId }),
        ...(profileFields.major !== undefined && { major: profileFields.major }),
        ...(profileFields.bio !== undefined && { bio: profileFields.bio }),
        ...(profileFields.birthday !== undefined && {
          birthday: profileFields.birthday ? new Date(profileFields.birthday) : null,
        }),
        ...(profileFields.hometown !== undefined && { hometown: profileFields.hometown }),
        ...(profileFields.tags && { tags: JSON.stringify(profileFields.tags) }),
        ...(profileFields.socialLinks && { socialLinks: JSON.stringify(profileFields.socialLinks) }),
        ...(profileFields.timeline && { timeline: JSON.stringify(profileFields.timeline) }),
      }

      if (Object.keys(profileData).length > 0) {
        await tx.userProfile.upsert({
          where: { userId },
          create: { userId, ...profileData },
          update: profileData,
        })
      }
    })

    return this.getMe(userId)
  }

  async getMyStats(userId: number) {
    const user = await this.prisma.user.findUnique({
      where: { id: userId },
      select: { createdAt: true },
    })
    if (!user) throw new NotFoundException('用户不存在')

    const myFloorIds = await this.prisma.diaryFloor
      .findMany({ where: { authorId: userId, deletedAt: null }, select: { id: true } })
      .then(rows => rows.map(r => r.id))

    const [floorCount, activityCount, likeCount] = await Promise.all([
      this.prisma.diaryFloor.count({
        where: { authorId: userId, status: 'PUBLISHED', deletedAt: null },
      }),
      this.prisma.activity.count({
        where: { organizerId: userId, deletedAt: null },
      }),
      this.prisma.like.count({
        where: { targetType: 'FLOOR', floorId: { in: myFloorIds } },
      }),
    ])

    const daysSinceJoined = Math.floor(
      (Date.now() - user.createdAt.getTime()) / (1000 * 60 * 60 * 24),
    )

    return { floorCount, activityCount, likeCount, daysSinceJoined }
  }

  // ─── 管理员功能 ─────────────────────────────────────────────

  async findAll(query: UserQueryDto) {
    const { page = 1, pageSize = 20, keyword } = query
    const { skip, take } = paginate(page, pageSize)

    const where = {
      deletedAt: null,
      ...(keyword
        ? {
            OR: [{ nickname: { contains: keyword } }, { profile: { realName: { contains: keyword } } }],
          }
        : {}),
    }

    const [items, total] = await Promise.all([
      this.prisma.user.findMany({
        where,
        skip,
        take,
        orderBy: { createdAt: 'desc' },
        select: { ...USER_SELECT, profile: { select: { realName: true, studentId: true, major: true } } },
      }),
      this.prisma.user.count({ where }),
    ])

    return toPaginatedResult(items, total, page, pageSize)
  }

  async findPending(query: UserQueryDto) {
    const { page = 1, pageSize = 20 } = query
    const { skip, take } = paginate(page, pageSize)

    const where = { approvalStatus: 'PENDING' as const, deletedAt: null }
    const [items, total] = await Promise.all([
      this.prisma.user.findMany({
        where,
        skip,
        take,
        orderBy: { createdAt: 'asc' },
        select: USER_SELECT,
      }),
      this.prisma.user.count({ where }),
    ])

    return toPaginatedResult(items, total, page, pageSize)
  }

  async approveUser(targetId: number, operatorId: number) {
    const user = await this.getExistingUser(targetId)
    if (user.approvalStatus !== 'PENDING') {
      return user
    }

    const updated = await this.prisma.user.update({
      where: { id: targetId },
      data: { approvalStatus: 'APPROVED', approvedBy: operatorId, approvedAt: new Date() },
    })

    await this.writeAuditLog(operatorId, 'APPROVE_USER', 'USER', targetId)
    return updated
  }

  async rejectUser(targetId: number, operatorId: number, reason?: string) {
    await this.getExistingUser(targetId)

    const updated = await this.prisma.user.update({
      where: { id: targetId },
      data: { approvalStatus: 'REJECTED' },
    })

    await this.writeAuditLog(operatorId, 'REJECT_USER', 'USER', targetId, reason)
    return updated
  }

  async setRole(targetId: number, operatorId: number, role: Role, operatorRole: Role) {
    await this.getExistingUser(targetId)

    // 只有 SUPER_ADMIN 能设置 ADMIN_L2+
    const adminRoles: Role[] = [Role.ADMIN_L2, Role.SUPER_ADMIN]
    if (adminRoles.includes(role) && operatorRole !== Role.SUPER_ADMIN) {
      throw new ForbiddenException('只有超级管理员可以设置此角色')
    }

    const updated = await this.prisma.user.update({
      where: { id: targetId },
      data: { role },
    })

    await this.writeAuditLog(operatorId, 'CHANGE_ROLE', 'USER', targetId, `设为 ${role}`)
    return updated
  }

  async banUser(targetId: number, operatorId: number, reason?: string) {
    await this.getExistingUser(targetId)
    const updated = await this.prisma.user.update({
      where: { id: targetId },
      data: { isActive: false },
    })
    await this.writeAuditLog(operatorId, 'BAN_USER', 'USER', targetId, reason)
    return updated
  }

  async unbanUser(targetId: number, operatorId: number) {
    await this.getExistingUser(targetId)
    const updated = await this.prisma.user.update({
      where: { id: targetId },
      data: { isActive: true },
    })
    await this.writeAuditLog(operatorId, 'UNBAN_USER', 'USER', targetId)
    return updated
  }

  async softDeleteUser(targetId: number, operatorId: number) {
    const user = await this.getExistingUser(targetId)
    
    // 超级管理员不能被删除
    if (user.role === Role.SUPER_ADMIN) {
      throw new ForbiddenException('不能删除超级管理员')
    }

    const updated = await this.prisma.user.update({
      where: { id: targetId },
      data: { deletedAt: new Date(), isActive: false },
    })
    
    await this.writeAuditLog(operatorId, 'DELETE_USER', 'USER', targetId)
    return updated
  }

  // ─── 私有方法 ──────────────────────────────────────────────

  private async getExistingUser(id: number) {
    const user = await this.prisma.user.findFirst({ where: { id, deletedAt: null } })
    if (!user) throw new NotFoundException('用户不存在')
    return user
  }

  // eslint-disable-next-line @typescript-eslint/no-explicit-any
  private formatUser(user: any) {
    return {
      id: user.id,
      nickname: user.nickname,
      avatarUrl: user.avatarUrl,
      role: user.role,
      approvalStatus: user.approvalStatus,
      isActive: user.isActive,
      createdAt: user.createdAt,
      profile: user.profile
        ? {
            realName: user.profile.realName,
            studentId: user.profile.studentId,
            major: user.profile.major,
            bio: user.profile.bio,
            birthday: user.profile.birthday,
            hometown: user.profile.hometown,
            tags: user.profile.tags ? JSON.parse(user.profile.tags) : [],
            socialLinks: user.profile.socialLinks ? JSON.parse(user.profile.socialLinks) : {},
            timeline: user.profile.timeline ? JSON.parse(user.profile.timeline) : [],
          }
        : null,
    }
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
