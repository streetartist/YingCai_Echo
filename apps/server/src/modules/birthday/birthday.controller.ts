import {
  Body,
  Controller,
  Delete,
  ForbiddenException,
  Get,
  Param,
  ParseIntPipe,
  Post,
  Query,
  UseGuards,
} from '@nestjs/common'
import { Role } from '@prisma/client'
import { IsBoolean, IsNotEmpty, IsOptional, IsString } from 'class-validator'
import { PrismaService } from '../../prisma/prisma.service'
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard'
import { ApprovedMemberGuard } from '../../common/guards/approved-member.guard'
import { CurrentUser, JwtPayload } from '../../common/decorators/current-user.decorator'

class CreateWishDto {
  @IsString()
  @IsNotEmpty()
  content!: string

  @IsOptional()
  @IsBoolean()
  isAnonymous?: boolean
}

@Controller('birthdays')
@UseGuards(JwtAuthGuard, ApprovedMemberGuard)
export class BirthdayController {
  constructor(private prisma: PrismaService) {}

  // 按月返回有生日的成员
  @Get('calendar')
  async getCalendar(@Query('month') month?: string) {
    const targetMonth = month ? parseInt(month) : new Date().getMonth() + 1

    const users = await this.prisma.user.findMany({
      where: {
        approvalStatus: 'APPROVED',
        isActive: true,
        deletedAt: null,
        profile: { birthday: { not: null } },
      },
      include: { profile: { select: { birthday: true } } },
    })

    return users
      .filter((u) => u.profile?.birthday && u.profile.birthday.getMonth() + 1 === targetMonth)
      .map((u) => ({
        user: { id: u.id, nickname: u.nickname, avatarUrl: u.avatarUrl },
        birthday: u.profile!.birthday!,
        day: u.profile!.birthday!.getDate(),
      }))
      .sort((a, b) => a.day - b.day)
  }

  // 未来 N 天内有生日的成员（含今天）
  @Get('upcoming')
  async getUpcoming(@Query('days') days?: string) {
    const windowDays = Math.min(Number(days) || 30, 365)
    const today = new Date()
    const mmdd = (d: Date) =>
      `${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`

    const users = await this.prisma.user.findMany({
      where: {
        approvalStatus: 'APPROVED',
        isActive: true,
        deletedAt: null,
        profile: { birthday: { not: null } },
      },
      include: { profile: { select: { birthday: true } } },
    })

    return users
      .filter((u) => u.profile?.birthday)
      .map((u) => {
        const birthday = u.profile!.birthday!
        const thisYear = new Date(today.getFullYear(), birthday.getMonth(), birthday.getDate())
        const nextYear = new Date(today.getFullYear() + 1, birthday.getMonth(), birthday.getDate())

        const diff =
          thisYear >= today
            ? Math.floor((thisYear.getTime() - today.getTime()) / 86400000)
            : Math.floor((nextYear.getTime() - today.getTime()) / 86400000)

        return {
          user: { id: u.id, nickname: u.nickname, avatarUrl: u.avatarUrl },
          birthday: mmdd(birthday),
          daysUntil: diff,
        }
      })
      .filter((r) => r.daysUntil <= windowDays)
      .sort((a, b) => a.daysUntil - b.daysUntil)
  }

  // 发送祝福
  @Post(':userId/wishes')
  async sendWish(
    @Param('userId', ParseIntPipe) userId: number,
    @CurrentUser() sender: JwtPayload,
    @Body() dto: CreateWishDto,
  ) {
    return this.prisma.birthdayWish.create({
      data: {
        senderId: sender.sub,
        receiverId: userId,
        content: dto.content,
        isAnonymous: dto.isAnonymous ?? false,
      },
    })
  }

  // 查看某人收到的祝福
  @Get(':userId/wishes')
  async getWishes(@Param('userId', ParseIntPipe) userId: number) {
    const wishes = await this.prisma.birthdayWish.findMany({
      where: { receiverId: userId, deletedAt: null },
      orderBy: { createdAt: 'desc' },
      include: {
        sender: { select: { id: true, nickname: true, avatarUrl: true } },
      },
    })

    return wishes.map((w) => ({
      id: w.id,
      content: w.content,
      isAnonymous: w.isAnonymous,
      sender: w.isAnonymous ? null : w.sender,
      createdAt: w.createdAt,
    }))
  }

  // 删除祝福
  @Delete('wishes/:id')
  async deleteWish(@Param('id', ParseIntPipe) id: number, @CurrentUser() user: JwtPayload) {
    const wish = await this.prisma.birthdayWish.findFirst({ where: { id, deletedAt: null } })
    if (!wish) return

    const isAdmin = (user.role as string) === Role.ADMIN_L1 || (user.role as string) === Role.ADMIN_L2 || (user.role as string) === Role.SUPER_ADMIN
    if (wish.senderId !== user.sub && !isAdmin) {
      throw new ForbiddenException('只有发送者或管理员可以删除')
    }

    return this.prisma.birthdayWish.update({
      where: { id },
      data: { deletedAt: new Date() },
    })
  }
}
