import {
  Body, Controller, Delete, Get, Param, ParseIntPipe,
  Post, Query, UseGuards,
} from '@nestjs/common'
import { Role } from '@prisma/client'
import { ActivityService } from './activity.service'
import { CreateActivityDto, ActivityQueryDto } from './dto/activity.dto'
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard'
import { RolesGuard } from '../../common/guards/roles.guard'
import { ApprovedMemberGuard } from '../../common/guards/approved-member.guard'
import { Roles } from '../../common/decorators/roles.decorator'
import { CurrentUser, JwtPayload } from '../../common/decorators/current-user.decorator'

@Controller('activities')
@UseGuards(JwtAuthGuard, ApprovedMemberGuard)
export class ActivityController {
  constructor(private activityService: ActivityService) {}

  @Get()
  findAll(@CurrentUser() user: JwtPayload, @Query() query: ActivityQueryDto) {
    return this.activityService.findAll(user.sub, query)
  }

  @Post()
  create(@CurrentUser() user: JwtPayload, @Body() dto: CreateActivityDto) {
    return this.activityService.create(user.sub, user.role as Role, dto)
  }

  @Get('pending')
  @UseGuards(RolesGuard)
  @Roles(Role.ADMIN_L1, Role.ADMIN_L2, Role.SUPER_ADMIN)
  findPending(@Query() query: ActivityQueryDto) {
    return this.activityService.findPending(query)
  }

  @Get(':id')
  findOne(@Param('id', ParseIntPipe) id: number, @CurrentUser() user: JwtPayload) {
    return this.activityService.findOne(id, user.sub)
  }

  @Get(':id/participants')
  getParticipants(@Param('id', ParseIntPipe) id: number) {
    return this.activityService.getParticipants(id)
  }

  @Post(':id/join')
  join(@Param('id', ParseIntPipe) id: number, @CurrentUser() user: JwtPayload) {
    return this.activityService.join(id, user.sub)
  }

  @Post(':id/leave')
  leave(@Param('id', ParseIntPipe) id: number, @CurrentUser() user: JwtPayload) {
    return this.activityService.leave(id, user.sub)
  }

  @Post(':id/approve')
  @UseGuards(RolesGuard)
  @Roles(Role.ADMIN_L1, Role.ADMIN_L2, Role.SUPER_ADMIN)
  approve(@Param('id', ParseIntPipe) id: number, @CurrentUser() user: JwtPayload) {
    return this.activityService.approve(id, user.sub)
  }

  @Post(':id/reject')
  @UseGuards(RolesGuard)
  @Roles(Role.ADMIN_L1, Role.ADMIN_L2, Role.SUPER_ADMIN)
  reject(
    @Param('id', ParseIntPipe) id: number,
    @CurrentUser() user: JwtPayload,
    @Body('reason') reason?: string,
  ) {
    return this.activityService.reject(id, user.sub, reason)
  }

  @Post(':id/cancel')
  cancel(@Param('id', ParseIntPipe) id: number, @CurrentUser() user: JwtPayload) {
    return this.activityService.cancel(id, user.sub, user.role as Role)
  }

  @Delete(':id')
  remove(@Param('id', ParseIntPipe) id: number, @CurrentUser() user: JwtPayload) {
    return this.activityService.remove(id, user.sub, user.role as Role)
  }
}
