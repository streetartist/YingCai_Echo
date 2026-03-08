import { BadRequestException, Injectable, NotFoundException } from '@nestjs/common'
import { PrismaService } from '../../prisma/prisma.service'
import { IsOptional, IsString } from 'class-validator'

export class CreateInviteCodeDto {
  @IsOptional()
  @IsString()
  expiresAt?: string
}

@Injectable()
export class InviteCodeService {
  constructor(private prisma: PrismaService) {}

  async create(adminId: number, dto: CreateInviteCodeDto) {
    const expiresAt = dto.expiresAt ? new Date(dto.expiresAt) : null
    return this.prisma.inviteCode.create({
      data: {
        code: this.generateCode(),
        createdById: adminId,
        expiresAt,
      },
    })
  }

  async findAll(page = 1, pageSize = 20) {
    const { skip, take } = this.paginate(page, pageSize)
    const [items, total] = await Promise.all([
      this.prisma.inviteCode.findMany({
        skip,
        take,
        orderBy: { createdAt: 'desc' },
        include: {
          createdBy: { select: { id: true, nickname: true } },
        },
      }),
      this.prisma.inviteCode.count(),
    ])
    return { items, total, page, pageSize }
  }

  async validate(code: string) {
    const invite = await this.prisma.inviteCode.findUnique({ where: { code } })
    if (!invite) {
      return { valid: false, reason: '邀请码不存在' }
    }
    if (!invite.isActive) {
      return { valid: false, reason: '邀请码已停用' }
    }
    if (invite.expiresAt && invite.expiresAt < new Date()) {
      return { valid: false, reason: '邀请码已过期' }
    }
    return { valid: true }
  }

  async deactivate(id: number) {
    const invite = await this.prisma.inviteCode.findUnique({ where: { id } })
    if (!invite) throw new NotFoundException('邀请码不存在')
    return this.prisma.inviteCode.update({
      where: { id },
      data: { isActive: false },
    })
  }

  async activate(id: number) {
    const invite = await this.prisma.inviteCode.findUnique({ where: { id } })
    if (!invite) throw new NotFoundException('邀请码不存在')
    return this.prisma.inviteCode.update({
      where: { id },
      data: { isActive: true },
    })
  }

  private paginate(page: number, pageSize: number) {
    return { skip: (page - 1) * pageSize, take: pageSize }
  }

  private generateCode(): string {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789'
    return Array.from({ length: 8 }, () => chars[Math.floor(Math.random() * chars.length)]).join('')
  }
}
