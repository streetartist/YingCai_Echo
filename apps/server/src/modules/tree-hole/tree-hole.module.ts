import { Module } from '@nestjs/common'
import { TreeHoleController } from './tree-hole.controller'
import { TreeHoleService } from './tree-hole.service'

@Module({
  controllers: [TreeHoleController],
  providers: [TreeHoleService],
})
export class TreeHoleModule {}
