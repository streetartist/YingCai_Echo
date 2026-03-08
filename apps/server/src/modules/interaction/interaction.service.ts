import { BadRequestException, Injectable, NotFoundException } from '@nestjs/common'
import { PrismaService } from '../../prisma/prisma.service'
import { CreateCommentDto, LikeDto } from './dto/interaction.dto'

const ANONYMOUS_USER = { id: 0, nickname: '匿名用户', avatarUrl: null, role: 'MEMBER' }

@Injectable()
export class InteractionService {
  constructor(private prisma: PrismaService) {}

  // ─── 评论 ──────────────────────────────────────────────────

  async getComments(targetType: string, targetId: number) {
    const field = this.targetField(targetType)
    const comments = await this.prisma.comment.findMany({
      where: { [field]: targetId, targetType, parentId: null, deletedAt: null },
      orderBy: { createdAt: 'asc' },
      include: {
        author: { select: { id: true, nickname: true, avatarUrl: true, role: true } },
        replies: {
          where: { deletedAt: null },
          orderBy: { createdAt: 'asc' },
          include: {
            author: { select: { id: true, nickname: true, avatarUrl: true, role: true } },
          },
        },
      },
    })

    return comments.map((c) => this.formatComment(c))
  }

  async addComment(userId: number, dto: CreateCommentDto) {
    this.validateTarget(dto)
    const comment = await this.prisma.comment.create({
      data: {
        authorId: userId,
        content: dto.content,
        isAnonymous: dto.isAnonymous ?? false,
        parentId: dto.parentId ?? null,
        targetType: dto.targetType,
        diaryId: dto.diaryId ?? null,
        treeHoleId: dto.treeHoleId ?? null,
        discussionId: dto.discussionId ?? null,
        activityId: dto.activityId ?? null,
      },
    })
    return { id: comment.id }
  }

  async deleteComment(commentId: number, userId: number, role: string) {
    const comment = await this.prisma.comment.findFirst({ where: { id: commentId, deletedAt: null } })
    if (!comment) throw new NotFoundException('评论不存在')
    
    const isAdmin = ['ADMIN_L1', 'ADMIN_L2', 'SUPER_ADMIN'].includes(role)
    if (comment.authorId !== userId && !isAdmin) {
      throw new BadRequestException('无权删除')
    }
    return this.prisma.comment.update({ where: { id: commentId }, data: { deletedAt: new Date() } })
  }

  // ─── 点赞 ──────────────────────────────────────────────────

  async like(userId: number, dto: LikeDto) {
    this.validateLikeTarget(dto)
    const { targetType, floorId, treeHoleId, discussionId, activityId } = dto

    const existing = await this.findLike(userId, dto)
    if (existing) throw new BadRequestException('已点赞')

    return this.prisma.like.create({
      data: {
        userId,
        targetType,
        floorId: floorId ?? null,
        treeHoleId: treeHoleId ?? null,
        discussionId: discussionId ?? null,
        activityId: activityId ?? null,
      },
    })
  }

  async unlike(userId: number, dto: LikeDto) {
    this.validateLikeTarget(dto)
    const existing = await this.findLike(userId, dto)
    if (!existing) throw new BadRequestException('未点赞')
    return this.prisma.like.delete({ where: { id: existing.id } })
  }

  // ─── 私有 ──────────────────────────────────────────────────

  private targetField(targetType: string): string {
    const map: Record<string, string> = {
      DIARY: 'diaryId',
      TREE_HOLE: 'treeHoleId',
      DISCUSSION: 'discussionId',
      ACTIVITY: 'activityId',
    }
    return map[targetType] ?? 'diaryId'
  }

  private validateTarget(dto: CreateCommentDto) {
    const idExists =
      dto.diaryId || dto.treeHoleId || dto.discussionId || dto.activityId
    if (!idExists) throw new BadRequestException('必须提供目标ID')
  }

  private validateLikeTarget(dto: LikeDto) {
    const idExists = dto.floorId || dto.treeHoleId || dto.discussionId || dto.activityId
    if (!idExists) throw new BadRequestException('必须提供目标ID')
  }

  private async findLike(userId: number, dto: LikeDto) {
    return this.prisma.like.findFirst({
      where: {
        userId,
        targetType: dto.targetType,
        floorId: dto.floorId ?? null,
        treeHoleId: dto.treeHoleId ?? null,
        discussionId: dto.discussionId ?? null,
        activityId: dto.activityId ?? null,
      },
    })
  }

  // eslint-disable-next-line @typescript-eslint/no-explicit-any
  private formatComment(c: any) {
    return {
      id: c.id,
      author: c.isAnonymous ? ANONYMOUS_USER : c.author,
      isAnonymous: c.isAnonymous,
      content: c.content,
      parentId: c.parentId,
      createdAt: c.createdAt,
      replies: (c.replies ?? []).map((r: any) => ({
        id: r.id,
        author: r.isAnonymous ? ANONYMOUS_USER : r.author,
        isAnonymous: r.isAnonymous,
        content: r.content,
        parentId: r.parentId,
        createdAt: r.createdAt,
      })),
    }
  }
}
