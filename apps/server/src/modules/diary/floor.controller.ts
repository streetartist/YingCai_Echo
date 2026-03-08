import {
  Body, Controller, Delete, Get, Param, ParseIntPipe,
  Patch, Post, Query, UseGuards,
} from '@nestjs/common'
import { Role } from '@prisma/client'
import { FloorService } from './floor.service'
import { CreateFloorDto, FloorQueryDto, RejectFloorDto, UpdateFloorDto } from './dto/floor.dto'
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard'
import { RolesGuard } from '../../common/guards/roles.guard'
import { ApprovedMemberGuard } from '../../common/guards/approved-member.guard'
import { Roles } from '../../common/decorators/roles.decorator'
import { CurrentUser, JwtPayload } from '../../common/decorators/current-user.decorator'

@Controller('diaries/:diaryId/floors')
@UseGuards(JwtAuthGuard, ApprovedMemberGuard)
export class FloorController {
  constructor(private floorService: FloorService) {}

  @Get()
  findAll(
    @Param('diaryId', ParseIntPipe) diaryId: number,
    @CurrentUser() user: JwtPayload,
    @Query() query: FloorQueryDto,
  ) {
    return this.floorService.findFloors(diaryId, user.sub, query)
  }

  @Post()
  addFloor(
    @Param('diaryId', ParseIntPipe) diaryId: number,
    @CurrentUser() user: JwtPayload,
    @Body() dto: CreateFloorDto,
  ) {
    return this.floorService.addFloor(diaryId, user.sub, user.role as Role, dto)
  }

  @Get('pending')
  @UseGuards(RolesGuard)
  @Roles(Role.ADMIN_L1, Role.ADMIN_L2, Role.SUPER_ADMIN)
  findPending(@Query() query: FloorQueryDto) {
    return this.floorService.findPendingFloors(query)
  }

  @Patch(':floorId')
  update(
    @Param('floorId', ParseIntPipe) floorId: number,
    @CurrentUser() user: JwtPayload,
    @Body() dto: UpdateFloorDto,
  ) {
    return this.floorService.updateFloor(floorId, user.sub, user.role as Role, dto)
  }

  @Delete(':floorId')
  remove(@Param('floorId', ParseIntPipe) floorId: number, @CurrentUser() user: JwtPayload) {
    return this.floorService.deleteFloor(floorId, user.sub, user.role as Role)
  }

  @Post(':floorId/approve')
  @UseGuards(RolesGuard)
  @Roles(Role.ADMIN_L1, Role.ADMIN_L2, Role.SUPER_ADMIN)
  approve(
    @Param('floorId', ParseIntPipe) floorId: number,
    @CurrentUser() user: JwtPayload,
  ) {
    return this.floorService.approveFloor(floorId, user.sub)
  }

  @Post(':floorId/reject')
  @UseGuards(RolesGuard)
  @Roles(Role.ADMIN_L1, Role.ADMIN_L2, Role.SUPER_ADMIN)
  reject(
    @Param('floorId', ParseIntPipe) floorId: number,
    @CurrentUser() user: JwtPayload,
    @Body() dto: RejectFloorDto,
  ) {
    return this.floorService.rejectFloor(floorId, user.sub, dto)
  }
}
