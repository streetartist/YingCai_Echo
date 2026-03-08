import {
  Body,
  Controller,
  Delete,
  Get,
  Param,
  ParseIntPipe,
  Post,
  Query,
  UseGuards,
} from '@nestjs/common'
import { Role } from '@prisma/client'
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard'
import { RolesGuard } from '../../common/guards/roles.guard'
import { ApprovedMemberGuard } from '../../common/guards/approved-member.guard'
import { Roles } from '../../common/decorators/roles.decorator'
import { CurrentUser, JwtPayload } from '../../common/decorators/current-user.decorator'
import { CreateInviteCodeDto, InviteCodeService } from './invite-code.service'

@Controller('invite-codes')
export class InviteCodeController {
  constructor(private inviteCodeService: InviteCodeService) {}

  @Post()
  @UseGuards(JwtAuthGuard, ApprovedMemberGuard, RolesGuard)
  @Roles(Role.SUPER_ADMIN)
  create(@CurrentUser() user: JwtPayload, @Body() dto: CreateInviteCodeDto) {
    return this.inviteCodeService.create(user.sub, dto)
  }

  @Get()
  @UseGuards(JwtAuthGuard, ApprovedMemberGuard, RolesGuard)
  @Roles(Role.SUPER_ADMIN)
  findAll(@Query('page') page?: string, @Query('pageSize') pageSize?: string) {
    return this.inviteCodeService.findAll(Number(page) || 1, Number(pageSize) || 20)
  }

  @Get('validate/:code')
  validate(@Param('code') code: string) {
    return this.inviteCodeService.validate(code)
  }

  // 停用邀请码
  @Delete(':id')
  @UseGuards(JwtAuthGuard, ApprovedMemberGuard, RolesGuard)
  @Roles(Role.SUPER_ADMIN)
  deactivate(@Param('id', ParseIntPipe) id: number) {
    return this.inviteCodeService.deactivate(id)
  }

  // 重新启用邀请码
  @Post(':id/activate')
  @UseGuards(JwtAuthGuard, ApprovedMemberGuard, RolesGuard)
  @Roles(Role.SUPER_ADMIN)
  activate(@Param('id', ParseIntPipe) id: number) {
    return this.inviteCodeService.activate(id)
  }
}
