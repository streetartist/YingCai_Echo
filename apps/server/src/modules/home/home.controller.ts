import {
  Body,
  Controller,
  Delete,
  ForbiddenException,
  Get,
  Param,
  ParseIntPipe,
  Post,
  Patch,
  Query,
  UseGuards,
} from '@nestjs/common'
import { ContentStatus, Role } from '@prisma/client'
import { IsBoolean, IsNotEmpty, IsOptional, IsString } from 'class-validator'
import { PrismaService } from '../../prisma/prisma.service'
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard'
import { RolesGuard } from '../../common/guards/roles.guard'
import { ApprovedMemberGuard } from '../../common/guards/approved-member.guard'
import { Roles } from '../../common/decorators/roles.decorator'
import { CurrentUser, JwtPayload } from '../../common/decorators/current-user.decorator'

class CreateAnnouncementDto {
  @IsString() @IsNotEmpty() title!: string
  @IsString() @IsNotEmpty() content!: string
  @IsOptional() @IsBoolean() isPinned?: boolean
  @IsOptional() @IsString() expiresAt?: string
}

class CreateRecommendationDto {
  @IsString() @IsNotEmpty() date!: string
  @IsString() @IsNotEmpty() type!: string
  @IsString() @IsNotEmpty() title!: string
  @IsString() @IsNotEmpty() content!: string
  @IsOptional() @IsString() sourceUrl?: string
}

@Controller('home')
@UseGuards(JwtAuthGuard, ApprovedMemberGuard)
export class HomeController {
  constructor(private prisma: PrismaService) {}

  // ─── 公告 ─────────────────────────────────────────────────

  @Get('announcements')
  async getAnnouncements(@Query('limit') limit?: string) {
    const take = Math.min(Number(limit) || 10, 50)
    return this.prisma.announcement.findMany({
      where: {
        status: ContentStatus.PUBLISHED,
        deletedAt: null,
        OR: [{ expiresAt: null }, { expiresAt: { gt: new Date() } }],
      },
      orderBy: [{ isPinned: 'desc' }, { createdAt: 'desc' }],
      take,
      include: { author: { select: { id: true, nickname: true, avatarUrl: true, role: true } } },
    })
  }

  @Post('announcements')
  @UseGuards(RolesGuard)
  @Roles(Role.CLASS_OFFICER)
  async createAnnouncement(@CurrentUser() user: JwtPayload, @Body() dto: CreateAnnouncementDto) {
    return this.prisma.announcement.create({
      data: {
        title: dto.title,
        content: dto.content,
        isPinned: dto.isPinned ?? false,
        authorId: user.sub,
        status: ContentStatus.PUBLISHED,
        expiresAt: dto.expiresAt ? new Date(dto.expiresAt) : null,
      },
    })
  }

  @Patch('announcements/:id')
  @UseGuards(RolesGuard)
  @Roles(Role.CLASS_OFFICER)
  async updateAnnouncement(
    @Param('id', ParseIntPipe) id: number,
    @Body() dto: Partial<CreateAnnouncementDto>,
  ) {
    return this.prisma.announcement.update({
      where: { id },
      data: {
        ...(dto.title && { title: dto.title }),
        ...(dto.content && { content: dto.content }),
        ...(dto.isPinned !== undefined && { isPinned: dto.isPinned }),
        ...(dto.expiresAt !== undefined && { expiresAt: dto.expiresAt ? new Date(dto.expiresAt) : null }),
      },
    })
  }

  @Delete('announcements/:id')
  async deleteAnnouncement(@Param('id', ParseIntPipe) id: number, @CurrentUser() user: JwtPayload) {
    const announcement = await this.prisma.announcement.findUnique({ where: { id } })
    if (!announcement) return
    
    const isAdmin = (user.role as string) === Role.ADMIN_L1 || (user.role as string) === Role.ADMIN_L2 || (user.role as string) === Role.SUPER_ADMIN
    if (announcement.authorId !== user.sub && !isAdmin) {
      throw new ForbiddenException('只有作者或管理员可以删除')
    }

    return this.prisma.announcement.update({
      where: { id },
      data: { deletedAt: new Date() },
    })
  }

  // ─── 今日推荐 ─────────────────────────────────────────────

  @Get('recommendations/today')
  async getTodayRecommendations() {
    const today = new Date()
    today.setHours(0, 0, 0, 0)
    const tomorrow = new Date(today)
    tomorrow.setDate(tomorrow.getDate() + 1)

    return this.prisma.dailyRecommendation.findMany({
      where: {
        date: { gte: today, lt: tomorrow },
      },
    })
  }

  @Post('recommendations')
  @UseGuards(RolesGuard)
  @Roles(Role.CLASS_OFFICER)
  async createRecommendation(@Body() dto: CreateRecommendationDto) {
    return this.prisma.dailyRecommendation.upsert({
      where: { date_type: { date: new Date(dto.date), type: dto.type } },
      create: {
        date: new Date(dto.date),
        type: dto.type,
        title: dto.title,
        content: dto.content,
        sourceUrl: dto.sourceUrl,
      },
      update: {
        title: dto.title,
        content: dto.content,
        sourceUrl: dto.sourceUrl,
      },
    })
  }
}
