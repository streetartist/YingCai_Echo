import { CanActivate, ExecutionContext, ForbiddenException, Injectable } from '@nestjs/common'
import { Reflector } from '@nestjs/core'
import { Role } from '@prisma/client'
import { ROLES_KEY } from '../decorators/roles.decorator'

const ROLE_HIERARCHY: Record<Role, number> = {
  [Role.MEMBER]: 0,
  [Role.CLASS_OFFICER]: 1,
  [Role.ADMIN_L1]: 2,
  [Role.ADMIN_L2]: 3,
  [Role.SUPER_ADMIN]: 4,
}

@Injectable()
export class RolesGuard implements CanActivate {
  constructor(private reflector: Reflector) {}

  canActivate(ctx: ExecutionContext): boolean {
    const requiredRoles = this.reflector.getAllAndOverride<Role[]>(ROLES_KEY, [
      ctx.getHandler(),
      ctx.getClass(),
    ])

    if (!requiredRoles || requiredRoles.length === 0) return true

    const { user } = ctx.switchToHttp().getRequest()
    const userLevel = ROLE_HIERARCHY[user.role as Role] ?? -1
    const minRequired = Math.min(...requiredRoles.map((r) => ROLE_HIERARCHY[r]))

    if (userLevel < minRequired) {
      throw new ForbiddenException('权限不足')
    }

    return true
  }
}
