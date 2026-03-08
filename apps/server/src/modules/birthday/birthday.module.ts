import { Module } from '@nestjs/common'
import { BirthdayController } from './birthday.controller'

@Module({
  controllers: [BirthdayController],
})
export class BirthdayModule {}
