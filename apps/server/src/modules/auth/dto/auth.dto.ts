import { IsNotEmpty, IsOptional, IsString, MinLength, MaxLength, Matches } from 'class-validator'

export class RegisterDto {
  @IsString()
  @IsNotEmpty()
  @MinLength(3)
  @MaxLength(20)
  @Matches(/^[a-zA-Z0-9_]+$/, { message: '用户名只能包含字母、数字和下划线' })
  username!: string

  @IsString()
  @IsNotEmpty()
  @MinLength(8)
  password!: string

  @IsString()
  @IsNotEmpty()
  @MaxLength(20)
  nickname!: string

  @IsString()
  @IsNotEmpty()
  inviteCode!: string
}

export class LoginDto {
  @IsString()
  @IsNotEmpty()
  username!: string

  @IsString()
  @IsNotEmpty()
  password!: string
}

export class RefreshDto {
  @IsString()
  @IsNotEmpty()
  refreshToken!: string
}

export class LogoutDto {
  @IsOptional()
  @IsString()
  refreshToken?: string
}
