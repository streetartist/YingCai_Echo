import {
  BadRequestException,
  Inject,
  Injectable,
  NotFoundException,
  UnauthorizedException,
} from '@nestjs/common'
import { JwtService } from '@nestjs/jwt'
import { ConfigService } from '@nestjs/config'
import * as bcrypt from 'bcryptjs'
import type Redis from 'ioredis'
import { PrismaService } from '../../prisma/prisma.service'
import { REDIS_CLIENT } from '../../redis/redis.module'
import { LoginDto, RegisterDto } from './dto/auth.dto'

const REFRESH_TOKEN_PREFIX = 'refresh_token:'
const BLACKLIST_PREFIX = 'jwt_blacklist:'

@Injectable()
export class AuthService {
  constructor(
    private prisma: PrismaService,
    private jwtService: JwtService,
    private config: ConfigService,
    @Inject(REDIS_CLIENT) private redis: Redis,
  ) {}

  async register(dto: RegisterDto) {
    // 验证邀请码
    const invite = await this.prisma.inviteCode.findUnique({
      where: { code: dto.inviteCode },
    })

    if (!invite || !invite.isActive) {
      throw new BadRequestException('邀请码无效或已停用')
    }

    if (invite.expiresAt && invite.expiresAt < new Date()) {
      throw new BadRequestException('邀请码已过期')
    }

    // 检查用户名重复
    const existing = await this.prisma.user.findUnique({
      where: { username: dto.username },
    })
    if (existing) {
      throw new BadRequestException('用户名已被占用')
    }

    const passwordHash = await bcrypt.hash(dto.password, 10)

    // 事务：创建用户（邀请码可重复使用，不标记为已用）
    const user = await this.prisma.$transaction(async (tx) => {
      const newUser = await tx.user.create({
        data: {
          username: dto.username,
          passwordHash,
          nickname: dto.nickname,
          approvalStatus: 'APPROVED', // 邀请码直接激活
          isActive: true,
          profile: { create: {} },
        },
      })

      return newUser
    })

    const tokens = await this.issueTokens(user.id, user.role)

    return {
      ...tokens,
      user: {
        id: user.id,
        username: user.username,
        nickname: user.nickname,
        avatarUrl: user.avatarUrl,
        role: user.role,
        approvalStatus: user.approvalStatus,
        isActive: user.isActive,
        createdAt: user.createdAt,
      },
    }
  }

  async login(dto: LoginDto) {
    const user = await this.prisma.user.findFirst({
      where: {
        username: dto.username,
        deletedAt: null,
      },
      include: { profile: true },
    })

    if (!user || !user.passwordHash) {
      throw new UnauthorizedException('账号或密码错误')
    }

    const passwordMatch = await bcrypt.compare(dto.password, user.passwordHash)
    if (!passwordMatch) {
      throw new UnauthorizedException('账号或密码错误')
    }

    if (!user.isActive) {
      throw new UnauthorizedException('账号已被封禁')
    }

    const tokens = await this.issueTokens(user.id, user.role)

    return {
      ...tokens,
      user: {
        id: user.id,
        username: user.username,
        nickname: user.nickname,
        avatarUrl: user.avatarUrl,
        role: user.role,
        approvalStatus: user.approvalStatus,
        isActive: user.isActive,
        createdAt: user.createdAt,
        profile: user.profile,
      },
    }
  }

  async refresh(refreshToken: string) {
    const stored = await this.redis.get(`${REFRESH_TOKEN_PREFIX}${refreshToken}`)
    if (!stored) throw new UnauthorizedException('Refresh token 无效或已过期')

    const payload = JSON.parse(stored) as { userId: number; role: string }
    await this.redis.del(`${REFRESH_TOKEN_PREFIX}${refreshToken}`)

    const user = await this.prisma.user.findUnique({
      where: { id: payload.userId },
      select: { id: true, role: true, isActive: true },
    })
    if (!user || !user.isActive) throw new UnauthorizedException('账号不可用')

    return this.issueTokens(user.id, user.role)
  }

  async logout(accessToken: string) {
    try {
      const payload = this.jwtService.decode(accessToken) as { exp: number }
      const ttl = payload.exp - Math.floor(Date.now() / 1000)
      if (ttl > 0) {
        await this.redis.setex(`${BLACKLIST_PREFIX}${accessToken}`, ttl, '1')
      }
    } catch {
      // token 已过期，忽略
    }
  }

  async isTokenBlacklisted(token: string): Promise<boolean> {
    return !!(await this.redis.get(`${BLACKLIST_PREFIX}${token}`))
  }

  // 微信登录占位（待未来实现）
  async wechatLogin(_code: string): Promise<never> {
    throw new BadRequestException('微信登录功能即将上线')
  }

  private async issueTokens(userId: number, role: string) {
    const payload = { sub: userId, role }

    const accessToken = this.jwtService.sign(payload, {
      expiresIn: this.config.get('jwt.accessExpiresIn'),
    })

    const refreshToken = this.generateRefreshToken()
    const refreshTtlSec = 7 * 24 * 3600
    await this.redis.setex(
      `${REFRESH_TOKEN_PREFIX}${refreshToken}`,
      refreshTtlSec,
      JSON.stringify({ userId, role }),
    )

    return { accessToken, refreshToken }
  }

  private generateRefreshToken(): string {
    return [...Array(64)].map(() => Math.random().toString(36)[2]).join('')
  }
}
