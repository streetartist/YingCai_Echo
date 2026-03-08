import {
  Body, Controller, Delete, Get, Param, ParseIntPipe,
  Patch, Post, Query, UseGuards,
} from '@nestjs/common'
import { Role } from '@prisma/client'
import { UsersService } from './users.service'
import { UpdateProfileDto, UserQueryDto } from './dto/user.dto'
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard'
import { RolesGuard } from '../../common/guards/roles.guard'
import { ApprovedMemberGuard } from '../../common/guards/approved-member.guard'
import { Roles } from '../../common/decorators/roles.decorator'
import { CurrentUser, JwtPayload } from '../../common/decorators/current-user.decorator'

@Controller('users')
@UseGuards(JwtAuthGuard)
export class UsersController {
  constructor(private usersService: UsersService) {}

  @Get('members')
  @UseGuards(ApprovedMemberGuard)
  getMembers(@Query() query: UserQueryDto) {
    return this.usersService.getMembers(query)
  }

  @Get('me')
  getMe(@CurrentUser() user: JwtPayload) {
    return this.usersService.getMe(user.sub)
  }

  @Get('me/stats')
  getMyStats(@CurrentUser() user: JwtPayload) {
    return this.usersService.getMyStats(user.sub)
  }

  @Patch('me')
  @UseGuards(ApprovedMemberGuard)
  updateProfile(@CurrentUser() user: JwtPayload, @Body() dto: UpdateProfileDto) {
    return this.usersService.updateProfile(user.sub, dto)
  }

  @Get('pending')
  @UseGuards(RolesGuard)
  @Roles(Role.ADMIN_L2, Role.SUPER_ADMIN)
  findPending(@Query() query: UserQueryDto) {
    return this.usersService.findPending(query)
  }

  @Get()
  @UseGuards(RolesGuard)
  @Roles(Role.ADMIN_L1, Role.ADMIN_L2, Role.SUPER_ADMIN)
  findAll(@Query() query: UserQueryDto) {
    return this.usersService.findAll(query)
  }

  @Get(':id')
  @UseGuards(ApprovedMemberGuard)
  getProfile(@Param('id', ParseIntPipe) id: number) {
    return this.usersService.getProfile(id)
  }

  @Post(':id/approve')
  @UseGuards(RolesGuard)
  @Roles(Role.ADMIN_L2, Role.SUPER_ADMIN)
  approve(@Param('id', ParseIntPipe) id: number, @CurrentUser() user: JwtPayload) {
    return this.usersService.approveUser(id, user.sub)
  }

  @Post(':id/reject')
  @UseGuards(RolesGuard)
  @Roles(Role.ADMIN_L2, Role.SUPER_ADMIN)
  reject(
    @Param('id', ParseIntPipe) id: number,
    @CurrentUser() user: JwtPayload,
    @Body('reason') reason?: string,
  ) {
    return this.usersService.rejectUser(id, user.sub, reason)
  }

  @Patch(':id/role')
  @UseGuards(RolesGuard)
  @Roles(Role.SUPER_ADMIN)
  setRole(
    @Param('id', ParseIntPipe) id: number,
    @CurrentUser() user: JwtPayload,
    @Body('role') role: Role,
  ) {
    return this.usersService.setRole(id, user.sub, role, user.role as Role)
  }

  @Post(':id/ban')
  @UseGuards(RolesGuard)
  @Roles(Role.ADMIN_L2, Role.SUPER_ADMIN)
  ban(
    @Param('id', ParseIntPipe) id: number,
    @CurrentUser() user: JwtPayload,
    @Body('reason') reason?: string,
  ) {
    return this.usersService.banUser(id, user.sub, reason)
  }

  @Post(':id/unban')
  @UseGuards(RolesGuard)
  @Roles(Role.ADMIN_L2, Role.SUPER_ADMIN)
  unban(@Param('id', ParseIntPipe) id: number, @CurrentUser() user: JwtPayload) {
    return this.usersService.unbanUser(id, user.sub)
  }

  @Delete(':id')
  @UseGuards(RolesGuard)
  @Roles(Role.SUPER_ADMIN)
  delete(@Param('id', ParseIntPipe) id: number, @CurrentUser() user: JwtPayload) {
    return this.usersService.softDeleteUser(id, user.sub)
  }
}
