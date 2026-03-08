import {
  Body,
  Controller,
  Get,
  Param,
  Patch,
  Query,
  UseGuards,
} from '@nestjs/common'
import { Role } from '@prisma/client'
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard'
import { RolesGuard } from '../../common/guards/roles.guard'
import { ApprovedMemberGuard } from '../../common/guards/approved-member.guard'
import { Roles } from '../../common/decorators/roles.decorator'
import { CurrentUser, JwtPayload } from '../../common/decorators/current-user.decorator'
import { AdminService } from './admin.service'
import { IsNotEmpty } from 'class-validator'

class UpdateConfigDto {
  @IsNotEmpty()
  key!: string

  @IsNotEmpty()
  value: unknown
}

@Controller('admin')
@UseGuards(JwtAuthGuard, ApprovedMemberGuard)
export class AdminController {
  constructor(private adminService: AdminService) {}

  @Get('pending-summary')
  @UseGuards(RolesGuard)
  @Roles(Role.ADMIN_L1)
  getPendingSummary() {
    return this.adminService.getPendingSummary()
  }

  @Get('audit-logs')
  @UseGuards(RolesGuard)
  @Roles(Role.ADMIN_L1)
  getAuditLogs(@Query('page') page?: string, @Query('pageSize') pageSize?: string) {
    return this.adminService.getAuditLogs(Number(page) || 1, Number(pageSize) || 20)
  }

  @Get('stats')
  @UseGuards(RolesGuard)
  @Roles(Role.ADMIN_L1)
  getStats() {
    return this.adminService.getStats()
  }

  @Get('system-config')
  @UseGuards(RolesGuard)
  @Roles(Role.SUPER_ADMIN)
  getSystemConfig() {
    return this.adminService.getSystemConfig()
  }

  @Patch('system-config')
  @UseGuards(RolesGuard)
  @Roles(Role.SUPER_ADMIN)
  updateSystemConfig(@Body() dto: UpdateConfigDto, @CurrentUser() user: JwtPayload) {
    return this.adminService.updateSystemConfig(dto.key, dto.value, user.sub)
  }
}
