import { Injectable } from '@nestjs/common'
import { PrismaService } from '../../prisma/prisma.service'
import { paginate, toPaginatedResult } from '../../common/dto/pagination.dto'
import { ContentStatus } from '@prisma/client'

@Injectable()
export class AdminService {
  constructor(private prisma: PrismaService) {}

  async getPendingSummary() {
    const [diaries, floors, treeHoles, discussions] = await Promise.all([
      this.prisma.classDiary.count({ where: { approvalStatus: ContentStatus.PENDING_REVIEW, deletedAt: null } }),
      this.prisma.diaryFloor.count({ where: { status: ContentStatus.PENDING_REVIEW, deletedAt: null } }),
      this.prisma.treeHolePost.count({ where: { status: ContentStatus.PENDING_REVIEW, deletedAt: null } }),
      this.prisma.discussion.count({ where: { status: ContentStatus.PENDING_REVIEW, deletedAt: null } }),
    ])

    return { diaries, floors, treeHoles, discussions, total: diaries + floors + treeHoles + discussions }
  }

  async getAuditLogs(page = 1, pageSize = 20) {
    const { skip, take } = paginate(page, pageSize)
    const [items, total] = await Promise.all([
      this.prisma.auditLog.findMany({
        skip,
        take,
        orderBy: { createdAt: 'desc' },
        include: {
          operator: { select: { id: true, nickname: true, role: true } },
        },
      }),
      this.prisma.auditLog.count(),
    ])
    return toPaginatedResult(items, total, page, pageSize)
  }

  async getStats() {
    const [totalUsers, approvedUsers, pendingUsers, totalContent, totalActivities] = await Promise.all([
      this.prisma.user.count({ where: { deletedAt: null } }),
      this.prisma.user.count({ where: { approvalStatus: 'APPROVED', deletedAt: null } }),
      this.prisma.user.count({ where: { approvalStatus: 'PENDING', deletedAt: null } }),
      this.prisma.classDiary.count({ where: { approvalStatus: ContentStatus.PUBLISHED, deletedAt: null } }),
      this.prisma.activity.count({ where: { approvalStatus: ContentStatus.PUBLISHED, deletedAt: null } }),
    ])

    return {
      users: { total: totalUsers, approved: approvedUsers, pending: pendingUsers },
      content: { diaries: totalContent, activities: totalActivities },
    }
  }

  async getSystemConfig() {
    const configs = await this.prisma.systemConfig.findMany()
    return configs.reduce(
      (acc, c) => {
        try {
          acc[c.key] = JSON.parse(c.value)
        } catch {
          acc[c.key] = c.value
        }
        return acc
      },
      {} as Record<string, unknown>,
    )
  }

  async updateSystemConfig(key: string, value: unknown, operatorId: number) {
    return this.prisma.systemConfig.upsert({
      where: { key },
      create: { key, value: JSON.stringify(value), updatedById: operatorId },
      update: { value: JSON.stringify(value), updatedById: operatorId },
    })
  }
}
