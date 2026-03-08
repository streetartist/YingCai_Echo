import { CanActivate, ExecutionContext, ForbiddenException, Injectable } from '@nestjs/common'
import { PrismaService } from '../../prisma/prisma.service'

@Injectable()
export class ApprovedMemberGuard implements CanActivate {
  constructor(private prisma: PrismaService) {}

  async canActivate(ctx: ExecutionContext): Promise<boolean> {
    const { user } = ctx.switchToHttp().getRequest()

    const dbUser = await this.prisma.user.findUnique({
      where: { id: user.sub },
      select: { approvalStatus: true, isActive: true },
    })

    if (!dbUser || dbUser.approvalStatus !== 'APPROVED') {
      throw new ForbiddenException('账号尚未通过审批，请等待管理员审核')
    }

    if (!dbUser.isActive) {
      throw new ForbiddenException('账号已被封禁')
    }

    return true
  }
}
