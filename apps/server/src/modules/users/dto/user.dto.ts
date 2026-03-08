import { IsOptional, IsString, IsArray, MaxLength, IsDateString } from 'class-validator'
import { Transform } from 'class-transformer'

export class UpdateProfileDto {
  @IsOptional()
  @IsString()
  @MaxLength(20)
  nickname?: string

  @IsOptional()
  @IsString()
  avatarUrl?: string

  @IsOptional()
  @IsString()
  @MaxLength(50)
  realName?: string

  @IsOptional()
  @IsString()
  @MaxLength(20)
  studentId?: string

  @IsOptional()
  @IsString()
  @MaxLength(50)
  major?: string

  @IsOptional()
  @IsString()
  @MaxLength(500)
  bio?: string

  @IsOptional()
  @IsDateString()
  birthday?: string

  @IsOptional()
  @IsString()
  @MaxLength(50)
  hometown?: string

  @IsOptional()
  @IsArray()
  @IsString({ each: true })
  tags?: string[]

  @IsOptional()
  socialLinks?: Record<string, string>

  @IsOptional()
  timeline?: Array<{ title: string; date: string; description?: string }>
}

export class UserQueryDto {
  @IsOptional()
  @Transform(({ value }) => Number(value))
  page?: number = 1

  @IsOptional()
  @Transform(({ value }) => Number(value))
  pageSize?: number = 20

  @IsOptional()
  @IsString()
  keyword?: string
}
