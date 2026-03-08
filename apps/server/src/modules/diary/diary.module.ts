import { Module } from '@nestjs/common'
import { DiaryController } from './diary.controller'
import { DiaryService } from './diary.service'
import { FloorController } from './floor.controller'
import { FloorService } from './floor.service'

@Module({
  controllers: [DiaryController, FloorController],
  providers: [DiaryService, FloorService],
})
export class DiaryModule {}
