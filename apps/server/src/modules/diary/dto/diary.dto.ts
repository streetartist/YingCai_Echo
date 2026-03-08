import { IsArray, IsNotEmpty, IsOptional, IsString, MaxLength } from 'class-validator'
import { Transform } from 'class-transformer'
import { PaginationDto } from '../../../common/dto/pagination.dto'

export class CreateDiaryDto {
  @IsString()
  @IsNotEmpty()
  @MaxLength(50)
  title!: string

  @IsOptional()
  @IsString()
  @MaxLength(200)
  description?: string

  @IsOptional()
  @IsString()
  coverImage?: string

  @IsOptional()
  @IsArray()
  @IsString({ each: true })
  tags?: string[]
}

export class UpdateDiaryDto {
  @IsOptional()
  @IsString()
  @MaxLength(50)
  title?: string

  @IsOptional()
  @IsString()
  @MaxLength(200)
  description?: string

  @IsOptional()
  @IsString()
  coverImage?: string

  @IsOptional()
  @IsArray()
  @IsString({ each: true })
  tags?: string[]
}

export class DiaryQueryDto extends PaginationDto {
  @IsOptional()
  @IsString()
  keyword?: string

  @IsOptional()
  @IsString()
  tag?: string

  @IsOptional()
  @Transform(({ value }) => value === 'true')
  openOnly?: boolean
}

export class RejectDto {
  @IsOptional()
  @IsString()
  @MaxLength(200)
  reason?: string
}
