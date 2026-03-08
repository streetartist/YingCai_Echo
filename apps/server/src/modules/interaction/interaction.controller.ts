import {
  Body, Controller, Delete, Get, Param, ParseIntPipe,
  Post, Query, UseGuards,
} from '@nestjs/common'
import { InteractionService } from './interaction.service'
import { CreateCommentDto, LikeDto } from './dto/interaction.dto'
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard'
import { ApprovedMemberGuard } from '../../common/guards/approved-member.guard'
import { CurrentUser, JwtPayload } from '../../common/decorators/current-user.decorator'

@Controller('interactions')
@UseGuards(JwtAuthGuard, ApprovedMemberGuard)
export class InteractionController {
  constructor(private interactionService: InteractionService) {}

  // ─── 评论 ──────────────────────────────────────────────────

  @Get('comments')
  getComments(
    @Query('targetType') targetType: string,
    @Query('targetId', ParseIntPipe) targetId: number,
  ) {
    return this.interactionService.getComments(targetType, targetId)
  }

  @Post('comments')
  addComment(@CurrentUser() user: JwtPayload, @Body() dto: CreateCommentDto) {
    return this.interactionService.addComment(user.sub, dto)
  }

  @Delete('comments/:id')
  deleteComment(@Param('id', ParseIntPipe) id: number, @CurrentUser() user: JwtPayload) {
    return this.interactionService.deleteComment(id, user.sub, user.role as string)
  }

  // ─── 点赞 ──────────────────────────────────────────────────

  @Post('like')
  like(@CurrentUser() user: JwtPayload, @Body() dto: LikeDto) {
    return this.interactionService.like(user.sub, dto)
  }

  @Delete('like')
  unlike(@CurrentUser() user: JwtPayload, @Body() dto: LikeDto) {
    return this.interactionService.unlike(user.sub, dto)
  }
}
