import { IsString, MinLength, MaxLength, IsOptional, IsArray } from 'class-validator'
import { Transform } from 'class-transformer'

export class CreateDiscussionDto {
  @IsString()
  @MinLength(1)
  @MaxLength(100)
  title!: string

  @IsString()
  @MinLength(1)
  @MaxLength(10000)
  content!: string

  @IsOptional()
  @IsArray()
  @IsString({ each: true })
  tags?: string[]
}

export class DiscussionQueryDto {
  @IsOptional()
  @Transform(({ value }) => Number(value))
  page?: number = 1

  @IsOptional()
  @Transform(({ value }) => Number(value))
  pageSize?: number = 20

  @IsOptional()
  @IsString()
  keyword?: string

  @IsOptional()
  @IsString()
  tag?: string
}
