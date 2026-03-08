import { Module } from '@nestjs/common'
import { CultureController } from './culture.controller'

@Module({
  controllers: [CultureController],
})
export class CultureModule {}
