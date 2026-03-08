import { Module } from '@nestjs/common'
import { ConfigModule, ConfigService } from '@nestjs/config'
import { ThrottlerModule } from '@nestjs/throttler'
import { BullModule } from '@nestjs/bullmq'
import { ScheduleModule } from '@nestjs/schedule'
import configuration from './config/configuration'
import { PrismaModule } from './prisma/prisma.module'
import { RedisModule } from './redis/redis.module'
import { AuthModule } from './modules/auth/auth.module'
import { DiaryModule } from './modules/diary/diary.module'
import { UsersModule } from './modules/users/users.module'
import { TreeHoleModule } from './modules/tree-hole/tree-hole.module'
import { DiscussionModule } from './modules/discussion/discussion.module'
import { ActivityModule } from './modules/activity/activity.module'
import { InteractionModule } from './modules/interaction/interaction.module'
import { UploadModule } from './modules/upload/upload.module'
import { BirthdayModule } from './modules/birthday/birthday.module'
import { CultureModule } from './modules/culture/culture.module'
import { HomeModule } from './modules/home/home.module'
import { InviteCodeModule } from './modules/invite-code/invite-code.module'
import { ReportModule } from './modules/report/report.module'
import { AdminModule } from './modules/admin/admin.module'

@Module({
  imports: [
    // 配置
    ConfigModule.forRoot({
      isGlobal: true,
      load: [configuration],
      envFilePath: '.env',
    }),

    // 限流：全局 100次/分钟
    ThrottlerModule.forRoot([{ ttl: 60000, limit: 100 }]),

    // 定时任务
    ScheduleModule.forRoot(),

    // BullMQ（生日推送队列等）
    BullModule.forRootAsync({
      inject: [ConfigService],
      useFactory: (config: ConfigService) => ({
        connection: {
          host: config.get<string>('redis.host'),
          port: config.get<number>('redis.port'),
          password: config.get<string>('redis.password') || undefined,
        },
      }),
    }),

    // 数据库（全局）
    PrismaModule,

    // Redis（全局）
    RedisModule,

    // 业务模块
    AuthModule,
    UsersModule,
    HomeModule,
    DiaryModule,
    TreeHoleModule,
    DiscussionModule,
    ActivityModule,
    InteractionModule,
    UploadModule,
    BirthdayModule,
    CultureModule,
    InviteCodeModule,
    ReportModule,
    AdminModule,
  ],
})
export class AppModule {}
