import { Injectable } from '@nestjs/common'
import { ConfigService } from '@nestjs/config'
import * as Minio from 'minio'
import { randomUUID } from 'crypto'
import * as path from 'path'

@Injectable()
export class UploadService {
  private client: Minio.Client
  private bucket: string

  constructor(private config: ConfigService) {
    this.client = new Minio.Client({
      endPoint: config.get<string>('minio.endpoint')!,
      port: config.get<number>('minio.port')!,
      useSSL: config.get<boolean>('minio.useSSL')!,
      accessKey: config.get<string>('minio.accessKey')!,
      secretKey: config.get<string>('minio.secretKey')!,
    })
    this.bucket = config.get<string>('minio.bucket')!
  }

  async ensureBucket() {
    const exists = await this.client.bucketExists(this.bucket)
    if (!exists) {
      await this.client.makeBucket(this.bucket, 'cn-north-1')
      // 设置公开读策略
      const policy = JSON.stringify({
        Version: '2012-10-17',
        Statement: [
          {
            Effect: 'Allow',
            Principal: { AWS: ['*'] },
            Action: ['s3:GetObject'],
            Resource: [`arn:aws:s3:::${this.bucket}/*`],
          },
        ],
      })
      await this.client.setBucketPolicy(this.bucket, policy)
    }
  }

  async uploadFile(
    buffer: Buffer,
    originalName: string,
    mimeType: string,
    folder = 'uploads',
  ): Promise<string> {
    const ext = path.extname(originalName)
    const key = `${folder}/${randomUUID()}${ext}`

    await this.client.putObject(this.bucket, key, buffer, buffer.length, {
      'Content-Type': mimeType,
    })

    const publicUrl = this.config.get<string>('appPublicUrl')
    return `${publicUrl}/files/${key}`
  }

  async deleteFile(key: string) {
    await this.client.removeObject(this.bucket, key)
  }
}
