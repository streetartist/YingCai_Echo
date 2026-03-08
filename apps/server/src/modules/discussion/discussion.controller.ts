import {
  Body, Controller, Delete, Get, Param, ParseIntPipe,
  Post, Query, UseGuards,
} from '@nestjs/common'
import { Role } from '@prisma/client'
import { DiscussionService } from './discussion.service'
import { CreateDiscussionDto, DiscussionQueryDto } from './dto/discussion.dto'
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard'
import { RolesGuard } from '../../common/guards/roles.guard'
import { ApprovedMemberGuard } from '../../common/guards/approved-member.guard'
import { Roles } from '../../common/decorators/roles.decorator'
import { CurrentUser, JwtPayload } from '../../common/decorators/current-user.decorator'

@Controller('discussions')
@UseGuards(JwtAuthGuard, ApprovedMemberGuard)
export class DiscussionController {
  constructor(private discussionService: DiscussionService) {}

  @Get()
  findAll(@CurrentUser() user: JwtPayload, @Query() query: DiscussionQueryDto) {
    return this.discussionService.findAll(user.sub, query)
  }

  @Post()
  create(@CurrentUser() user: JwtPayload, @Body() dto: CreateDiscussionDto) {
    return this.discussionService.create(user.sub, user.role as Role, dto)
  }

  @Get('pending')
  @UseGuards(RolesGuard)
  @Roles(Role.ADMIN_L1, Role.ADMIN_L2, Role.SUPER_ADMIN)
  findPending(@Query() query: DiscussionQueryDto) {
    return this.discussionService.findPending(query)
  }

  @Get(':id')
  findOne(@Param('id', ParseIntPipe) id: number, @CurrentUser() user: JwtPayload) {
    return this.discussionService.findOne(id, user.sub)
  }

  @Post(':id/approve')
  @UseGuards(RolesGuard)
  @Roles(Role.ADMIN_L1, Role.ADMIN_L2, Role.SUPER_ADMIN)
  approve(@Param('id', ParseIntPipe) id: number, @CurrentUser() user: JwtPayload) {
    return this.discussionService.approve(id, user.sub)
  }

  @Post(':id/reject')
  @UseGuards(RolesGuard)
  @Roles(Role.ADMIN_L1, Role.ADMIN_L2, Role.SUPER_ADMIN)
  reject(
    @Param('id', ParseIntPipe) id: number,
    @CurrentUser() user: JwtPayload,
    @Body('reason') reason?: string,
  ) {
    return this.discussionService.reject(id, user.sub, reason)
  }

  @Post(':id/pin')
  @UseGuards(RolesGuard)
  @Roles(Role.CLASS_OFFICER, Role.ADMIN_L1, Role.ADMIN_L2, Role.SUPER_ADMIN)
  pin(@Param('id', ParseIntPipe) id: number, @CurrentUser() user: JwtPayload) {
    return this.discussionService.pin(id, user.sub, true)
  }

  @Post(':id/unpin')
  @UseGuards(RolesGuard)
  @Roles(Role.CLASS_OFFICER, Role.ADMIN_L1, Role.ADMIN_L2, Role.SUPER_ADMIN)
  unpin(@Param('id', ParseIntPipe) id: number, @CurrentUser() user: JwtPayload) {
    return this.discussionService.pin(id, user.sub, false)
  }

  @Delete(':id')
  remove(@Param('id', ParseIntPipe) id: number, @CurrentUser() user: JwtPayload) {
    return this.discussionService.remove(id, user.sub, user.role as Role)
  }
}
