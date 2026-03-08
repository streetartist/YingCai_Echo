import { Injectable, UnauthorizedException } from '@nestjs/common'
import { PassportStrategy } from '@nestjs/passport'
import { ExtractJwt, Strategy } from 'passport-jwt'
import { ConfigService } from '@nestjs/config'
import { AuthService } from './auth.service'
import type { JwtPayload } from '../../common/decorators/current-user.decorator'

@Injectable()
export class JwtStrategy extends PassportStrategy(Strategy) {
  constructor(
    config: ConfigService,
    private authService: AuthService,
  ) {
    super({
      jwtFromRequest: ExtractJwt.fromAuthHeaderAsBearerToken(),
      secretOrKey: config.get('jwt.publicKey'),
      algorithms: ['RS256'],
      passReqToCallback: true,
    })
  }

  async validate(req: { headers: { authorization?: string } }, payload: JwtPayload) {
    const token = req.headers.authorization?.replace('Bearer ', '')
    if (token && (await this.authService.isTokenBlacklisted(token))) {
      throw new UnauthorizedException('Token 已失效，请重新登录')
    }
    return payload
  }
}
