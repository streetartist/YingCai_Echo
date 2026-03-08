import { NestFactory } from '@nestjs/core'
import { FastifyAdapter, NestFastifyApplication } from '@nestjs/platform-fastify'
import { ValidationPipe } from '@nestjs/common'
import { ConfigService } from '@nestjs/config'
import multipart from '@fastify/multipart'
import { AppModule } from './app.module'
import { TransformInterceptor } from './common/interceptors/transform.interceptor'
import { AllExceptionsFilter } from './common/filters/http-exception.filter'

async function bootstrap() {
  const app = await NestFactory.create<NestFastifyApplication>(
    AppModule,
    new FastifyAdapter({ logger: process.env.NODE_ENV !== 'production' }),
  )

  const config = app.get(ConfigService)

  // 文件上传
  await app.register(multipart, { limits: { fileSize: 10 * 1024 * 1024 } })

  // 全局前缀
  app.setGlobalPrefix('api/v1')

  // 全局校验管道
  app.useGlobalPipes(
    new ValidationPipe({
      whitelist: true,
      transform: true,
      forbidNonWhitelisted: false,
    }),
  )

  // 全局响应格式
  app.useGlobalInterceptors(new TransformInterceptor())

  // 全局异常过滤
  app.useGlobalFilters(new AllExceptionsFilter())

  const port = config.get<number>('port') ?? 3000
  await app.listen(port, '0.0.0.0')
  console.log(`🚀 英才回响 API 启动成功，监听端口 ${port}`)
}

bootstrap()
