import { IsString, MinLength, MaxLength, IsOptional, IsDateString, IsNumber, Min } from 'class-validator'
import { Transform } from 'class-transformer'

export class CreateActivityDto {
  @IsString()
  @MinLength(1)
  @MaxLength(100)
  title!: string

  @IsString()
  @MinLength(1)
  @MaxLength(2000)
  description!: string

  @IsOptional()
  @IsString()
  coverImage?: string

  @IsString()
  type!: string // MEAL | SPORT | RUNNING | STUDY | OTHER

  @IsOptional()
  @IsString()
  @MaxLength(100)
  location?: string

  @IsDateString()
  startTime!: string

  @IsOptional()
  @IsDateString()
  endTime?: string

  @IsOptional()
  @IsNumber()
  @Min(1)
  maxParticipants?: number
}

export class ActivityQueryDto {
  @IsOptional()
  @Transform(({ value }) => Number(value))
  page?: number = 1

  @IsOptional()
  @Transform(({ value }) => Number(value))
  pageSize?: number = 20

  @IsOptional()
  @IsString()
  type?: string

  @IsOptional()
  @IsString()
  status?: string
}
