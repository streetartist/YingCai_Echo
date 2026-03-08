import {
  Body, Controller, Delete, Get, Param, ParseIntPipe,
  Post, Query, UseGuards,
} from '@nestjs/common'
import { Role } from '@prisma/client'
import { TreeHoleService } from './tree-hole.service'
import { CreateTreeHoleDto, TreeHoleQueryDto } from './dto/tree-hole.dto'
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard'
import { RolesGuard } from '../../common/guards/roles.guard'
import { ApprovedMemberGuard } from '../../common/guards/approved-member.guard'
import { Roles } from '../../common/decorators/roles.decorator'
import { CurrentUser, JwtPayload } from '../../common/decorators/current-user.decorator'

@Controller('tree-hole')
@UseGuards(JwtAuthGuard, ApprovedMemberGuard)
export class TreeHoleController {
  constructor(private treeHoleService: TreeHoleService) {}

  @Get()
  findAll(@CurrentUser() user: JwtPayload, @Query() query: TreeHoleQueryDto) {
    return this.treeHoleService.findAll(user.sub, query)
  }

  @Post()
  create(@CurrentUser() user: JwtPayload, @Body() dto: CreateTreeHoleDto) {
    return this.treeHoleService.create(user.sub, user.role as Role, dto)
  }

  @Get('pending')
  @UseGuards(RolesGuard)
  @Roles(Role.ADMIN_L1, Role.ADMIN_L2, Role.SUPER_ADMIN)
  findPending(@Query() query: TreeHoleQueryDto) {
    return this.treeHoleService.findPending(query)
  }

  @Get(':id')
  findOne(@Param('id', ParseIntPipe) id: number, @CurrentUser() user: JwtPayload) {
    return this.treeHoleService.findOne(id, user.sub)
  }

  @Post(':id/approve')
  @UseGuards(RolesGuard)
  @Roles(Role.ADMIN_L1, Role.ADMIN_L2, Role.SUPER_ADMIN)
  approve(@Param('id', ParseIntPipe) id: number, @CurrentUser() user: JwtPayload) {
    return this.treeHoleService.approve(id, user.sub)
  }

  @Post(':id/reject')
  @UseGuards(RolesGuard)
  @Roles(Role.ADMIN_L1, Role.ADMIN_L2, Role.SUPER_ADMIN)
  reject(
    @Param('id', ParseIntPipe) id: number,
    @CurrentUser() user: JwtPayload,
    @Body('reason') reason?: string,
  ) {
    return this.treeHoleService.reject(id, user.sub, reason)
  }

  @Delete(':id')
  remove(@Param('id', ParseIntPipe) id: number, @CurrentUser() user: JwtPayload) {
    return this.treeHoleService.remove(id, user.sub, user.role as Role)
  }

  @Get(':id/author')
  @UseGuards(RolesGuard)
  @Roles(Role.ADMIN_L2, Role.SUPER_ADMIN)
  revealAuthor(@Param('id', ParseIntPipe) id: number, @CurrentUser() user: JwtPayload) {
    return this.treeHoleService.revealAuthor(id, user.sub)
  }
}
