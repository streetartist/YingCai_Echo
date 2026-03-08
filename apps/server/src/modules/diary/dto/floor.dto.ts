import { IsArray, IsNotEmpty, IsOptional, IsString, MaxLength } from 'class-validator'
import { PaginationDto } from '../../../common/dto/pagination.dto'

export class CreateFloorDto {
  @IsString()
  @IsNotEmpty()
  @MaxLength(5000)
  content!: string

  @IsOptional()
  @IsArray()
  @IsString({ each: true })
  imageUrls?: string[]
}

export class UpdateFloorDto {
  @IsOptional()
  @IsString()
  @MaxLength(5000)
  content?: string

  @IsOptional()
  @IsArray()
  @IsString({ each: true })
  imageUrls?: string[]
}

export class FloorQueryDto extends PaginationDto {}

export class RejectFloorDto {
  @IsOptional()
  @IsString()
  @MaxLength(200)
  reason?: string
}
