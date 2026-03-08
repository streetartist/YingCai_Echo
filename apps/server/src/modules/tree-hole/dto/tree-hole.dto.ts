import { IsString, MinLength, MaxLength, IsOptional, IsBoolean } from 'class-validator'
import { Transform } from 'class-transformer'

export class CreateTreeHoleDto {
  @IsString()
  @MinLength(1)
  @MaxLength(2000)
  content!: string

  @IsOptional()
  @IsBoolean()
  isAnonymous?: boolean = true
}

export class TreeHoleQueryDto {
  @IsOptional()
  @Transform(({ value }) => Number(value))
  page?: number = 1

  @IsOptional()
  @Transform(({ value }) => Number(value))
  pageSize?: number = 20
}
