import { IsString, MinLength, MaxLength, IsOptional, IsBoolean, IsNumber, IsIn } from 'class-validator'

export class CreateCommentDto {
  @IsString()
  @MinLength(1)
  @MaxLength(1000)
  content!: string

  @IsOptional()
  @IsBoolean()
  isAnonymous?: boolean = false

  @IsOptional()
  @IsNumber()
  parentId?: number

  @IsString()
  @IsIn(['DIARY', 'TREE_HOLE', 'DISCUSSION', 'ACTIVITY'])
  targetType!: string

  @IsOptional()
  @IsNumber()
  diaryId?: number

  @IsOptional()
  @IsNumber()
  treeHoleId?: number

  @IsOptional()
  @IsNumber()
  discussionId?: number

  @IsOptional()
  @IsNumber()
  activityId?: number
}

export class LikeDto {
  @IsString()
  @IsIn(['FLOOR', 'TREE_HOLE', 'DISCUSSION', 'ACTIVITY'])
  targetType!: string

  @IsOptional()
  @IsNumber()
  floorId?: number

  @IsOptional()
  @IsNumber()
  treeHoleId?: number

  @IsOptional()
  @IsNumber()
  discussionId?: number

  @IsOptional()
  @IsNumber()
  activityId?: number
}
