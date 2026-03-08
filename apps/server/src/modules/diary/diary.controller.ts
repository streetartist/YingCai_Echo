import {
  Body, Controller, Delete, Get, Param, ParseIntPipe,
  Patch, Post, Query, UseGuards,
} from '@nestjs/common'
import { Role } from '@prisma/client'
import { DiaryService } from './diary.service'
import { CreateDiaryDto, DiaryQueryDto, RejectDto, UpdateDiaryDto } from './dto/diary.dto'
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard'
import { RolesGuard } from '../../common/guards/roles.guard'
import { ApprovedMemberGuard } from '../../common/guards/approved-member.guard'
import { Roles } from '../../common/decorators/roles.decorator'
import { CurrentUser, JwtPayload } from '../../common/decorators/current-user.decorator'

@Controller('diaries')
@UseGuards(JwtAuthGuard, ApprovedMemberGuard)
export class DiaryController {
  constructor(private diaryService: DiaryService) {}

  @Get()
  findAll(@CurrentUser() user: JwtPayload, @Query() query: DiaryQueryDto) {
    return this.diaryService.findAll(user.sub, query)
  }

  @Post()
  create(@CurrentUser() user: JwtPayload, @Body() dto: CreateDiaryDto) {
    return this.diaryService.create(user.sub, user.role as Role, dto)
  }

  @Get('pending')
  @UseGuards(RolesGuard)
  @Roles(Role.ADMIN_L1, Role.ADMIN_L2, Role.SUPER_ADMIN)
  findPending(@Query() query: DiaryQueryDto) {
    return this.diaryService.findPending(query)
  }

  @Get(':id')
  findOne(@Param('id', ParseIntPipe) id: number, @CurrentUser() user: JwtPayload) {
    return this.diaryService.findOne(id, user.sub)
  }

  @Patch(':id')
  update(
    @Param('id', ParseIntPipe) id: number,
    @CurrentUser() user: JwtPayload,
    @Body() dto: UpdateDiaryDto,
  ) {
    return this.diaryService.update(id, user.sub, user.role as Role, dto)
  }

  @Delete(':id')
  remove(@Param('id', ParseIntPipe) id: number, @CurrentUser() user: JwtPayload) {
    return this.diaryService.remove(id, user.sub, user.role as Role)
  }

  @Post(':id/close')
  @UseGuards(RolesGuard)
  @Roles(Role.CLASS_OFFICER, Role.ADMIN_L1, Role.ADMIN_L2, Role.SUPER_ADMIN)
  close(@Param('id', ParseIntPipe) id: number, @CurrentUser() user: JwtPayload) {
    return this.diaryService.closeDiary(id, user.sub, user.role as Role)
  }

  @Post(':id/reopen')
  @UseGuards(RolesGuard)
  @Roles(Role.CLASS_OFFICER, Role.ADMIN_L1, Role.ADMIN_L2, Role.SUPER_ADMIN)
  reopen(@Param('id', ParseIntPipe) id: number, @CurrentUser() user: JwtPayload) {
    return this.diaryService.reopenDiary(id, user.sub, user.role as Role)
  }

  @Post(':id/approve')
  @UseGuards(RolesGuard)
  @Roles(Role.ADMIN_L1, Role.ADMIN_L2, Role.SUPER_ADMIN)
  approve(@Param('id', ParseIntPipe) id: number, @CurrentUser() user: JwtPayload) {
    return this.diaryService.approve(id, user.sub)
  }

  @Post(':id/reject')
  @UseGuards(RolesGuard)
  @Roles(Role.ADMIN_L1, Role.ADMIN_L2, Role.SUPER_ADMIN)
  reject(
    @Param('id', ParseIntPipe) id: number,
    @CurrentUser() user: JwtPayload,
    @Body() dto: RejectDto,
  ) {
    return this.diaryService.reject(id, user.sub, dto)
  }
}
