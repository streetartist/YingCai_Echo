import { BadRequestException, Injectable, NotFoundException } from '@nestjs/common'
import { PrismaService } from '../../prisma/prisma.service'
import { paginate, toPaginatedResult } from '../../common/dto/pagination.dto'
import { IsEnum, IsNotEmpty, IsOptional, IsString } from 'class-validator'

export class CreateReportDto {
  @IsString()
  @IsNotEmpty()
  @IsEnum(['TREE_HOLE', 'DISCUSSION', 'ACTIVITY', 'COMMENT', 'DIARY_FLOOR'])
  targetType!: string

  @IsNotEmpty()
  targetId!: number

  @IsString()
  @IsNotEmpty()
  @IsEnum(['SPAM', 'INAPPROPRIATE', 'HARASSMENT', 'OTHER'])
  reason!: string

  @IsOptional()
  @IsString()
  description?: string
}

export class ResolveReportDto {
  @IsOptional()
  @IsString()
  note?: string

  @IsOptional()
  deleteContent?: boolean
}

@Injectable()
export class ReportService {
  constructor(private prisma: PrismaService) {}

  async create(reporterId: number, dto: CreateReportDto) {
    return this.prisma.report.create({
      data: {
        reporterId,
        targetType: dto.targetType,
        targetId: dto.targetId,
        reason: dto.reason,
        description: dto.description,
      },
    })
  }

  async findAll(page = 1, pageSize = 20, status?: string) {
    const { skip, take } = paginate(page, pageSize)
    const where = status ? { status } : {}

    const [items, total] = await Promise.all([
      this.prisma.report.findMany({
        where,
        skip,
        take,
        orderBy: { createdAt: 'desc' },
        include: {
          reporter: { select: { id: true, nickname: true } },
          resolvedBy: { select: { id: true, nickname: true } },
        },
      }),
      this.prisma.report.count({ where }),
    ])

    return toPaginatedResult(items, total, page, pageSize)
  }

  async resolve(id: number, operatorId: number, dto: ResolveReportDto) {
    const report = await this.prisma.report.findUnique({ where: { id } })
    if (!report) throw new NotFoundException('举报不存在')
    if (report.status !== 'PENDING') throw new BadRequestException('该举报已处理')

    // 可选：删除被举报内容
    if (dto.deleteContent) {
      await this.deleteTarget(report.targetType, report.targetId)
    }

    return this.prisma.report.update({
      where: { id },
      data: {
        status: 'RESOLVED',
        resolvedById: operatorId,
        resolvedAt: new Date(),
      },
    })
  }

  async dismiss(id: number, operatorId: number) {
    const report = await this.prisma.report.findUnique({ where: { id } })
    if (!report) throw new NotFoundException('举报不存在')
    if (report.status !== 'PENDING') throw new BadRequestException('该举报已处理')

    return this.prisma.report.update({
      where: { id },
      data: {
        status: 'DISMISSED',
        resolvedById: operatorId,
        resolvedAt: new Date(),
      },
    })
  }

  private async deleteTarget(targetType: string, targetId: number) {
    const now = new Date()
    switch (targetType) {
      case 'TREE_HOLE':
        await this.prisma.treeHolePost.update({ where: { id: targetId }, data: { deletedAt: now } })
        break
      case 'DISCUSSION':
        await this.prisma.discussion.update({ where: { id: targetId }, data: { deletedAt: now } })
        break
      case 'ACTIVITY':
        await this.prisma.activity.update({ where: { id: targetId }, data: { deletedAt: now } })
        break
      case 'COMMENT':
        await this.prisma.comment.update({ where: { id: targetId }, data: { deletedAt: now } })
        break
      case 'DIARY_FLOOR':
        await this.prisma.diaryFloor.update({ where: { id: targetId }, data: { deletedAt: now } })
        break
    }
  }
}
