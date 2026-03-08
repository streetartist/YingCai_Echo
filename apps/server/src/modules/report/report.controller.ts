import {
  Body,
  Controller,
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
import { CreateReportDto, ReportService, ResolveReportDto } from './report.service'

@Controller('reports')
@UseGuards(JwtAuthGuard, ApprovedMemberGuard)
export class ReportController {
  constructor(private reportService: ReportService) {}

  @Post()
  create(@CurrentUser() user: JwtPayload, @Body() dto: CreateReportDto) {
    return this.reportService.create(user.sub, dto)
  }

  @Get()
  @UseGuards(RolesGuard)
  @Roles(Role.ADMIN_L1)
  findAll(@Query('page') page?: string, @Query('pageSize') pageSize?: string, @Query('status') status?: string) {
    return this.reportService.findAll(Number(page) || 1, Number(pageSize) || 20, status)
  }

  @Post(':id/resolve')
  @UseGuards(RolesGuard)
  @Roles(Role.ADMIN_L1)
  resolve(
    @Param('id', ParseIntPipe) id: number,
    @CurrentUser() user: JwtPayload,
    @Body() dto: ResolveReportDto,
  ) {
    return this.reportService.resolve(id, user.sub, dto)
  }

  @Post(':id/dismiss')
  @UseGuards(RolesGuard)
  @Roles(Role.ADMIN_L1)
  dismiss(@Param('id', ParseIntPipe) id: number, @CurrentUser() user: JwtPayload) {
    return this.reportService.dismiss(id, user.sub)
  }
}
