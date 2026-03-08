import { Controller, Get, Patch, Body, UseGuards } from '@nestjs/common'
import { Role } from '@prisma/client'
import { PrismaService } from '../../prisma/prisma.service'
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard'
import { RolesGuard } from '../../common/guards/roles.guard'
import { ApprovedMemberGuard } from '../../common/guards/approved-member.guard'
import { Roles } from '../../common/decorators/roles.decorator'
import { CurrentUser, JwtPayload } from '../../common/decorators/current-user.decorator'
import { IsOptional, IsString } from 'class-validator'

class UpdateCultureDto {
  @IsOptional() @IsString() className?: string
  @IsOptional() @IsString() slogan?: string
  @IsOptional() @IsString() emblemUrl?: string
  @IsOptional() @IsString() flagUrl?: string
  @IsOptional() @IsString() introduction?: string
  @IsOptional() @IsString() history?: string // JSON
  @IsOptional() @IsString() foundedAt?: string
}

@Controller('culture')
export class CultureController {
  constructor(private prisma: PrismaService) {}

  @Get()
  @UseGuards(JwtAuthGuard, ApprovedMemberGuard)
  async get() {
    return this.prisma.classCulture.findFirst()
  }

  @Patch()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.CLASS_OFFICER, Role.ADMIN_L2, Role.SUPER_ADMIN)
  async update(@Body() dto: UpdateCultureDto, @CurrentUser() _user: JwtPayload) {
    const existing = await this.prisma.classCulture.findFirst()
    if (existing) {
      return this.prisma.classCulture.update({
        where: { id: existing.id },
        data: {
          ...(dto.className && { className: dto.className }),
          ...(dto.slogan !== undefined && { slogan: dto.slogan }),
          ...(dto.emblemUrl !== undefined && { emblemUrl: dto.emblemUrl }),
          ...(dto.flagUrl !== undefined && { flagUrl: dto.flagUrl }),
          ...(dto.introduction !== undefined && { introduction: dto.introduction }),
          ...(dto.history !== undefined && { history: dto.history }),
          ...(dto.foundedAt !== undefined && { foundedAt: new Date(dto.foundedAt) }),
        },
      })
    } else {
      return this.prisma.classCulture.create({
        data: {
          className: dto.className ?? '',
          slogan: dto.slogan,
          emblemUrl: dto.emblemUrl,
          flagUrl: dto.flagUrl,
          introduction: dto.introduction,
          history: dto.history,
          foundedAt: dto.foundedAt ? new Date(dto.foundedAt) : null,
        },
      })
    }
  }
}
