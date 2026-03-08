import {
  Controller, Post, Req, UseGuards, BadRequestException,
} from '@nestjs/common'
import { UploadService } from './upload.service'
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard'
import { ApprovedMemberGuard } from '../../common/guards/approved-member.guard'
import type { FastifyRequest } from 'fastify'

const ALLOWED_MIME = ['image/jpeg', 'image/png', 'image/webp', 'image/gif']
const MAX_SIZE = 10 * 1024 * 1024 // 10MB

@Controller('upload')
@UseGuards(JwtAuthGuard, ApprovedMemberGuard)
export class UploadController {
  constructor(private uploadService: UploadService) {}

  @Post('image')
  async uploadImage(@Req() req: FastifyRequest) {
    const data = await req.file()
    if (!data) throw new BadRequestException('未上传文件')

    if (!ALLOWED_MIME.includes(data.mimetype)) {
      throw new BadRequestException('仅支持 JPG/PNG/WebP/GIF 格式')
    }

    const chunks: Buffer[] = []
    for await (const chunk of data.file) {
      chunks.push(chunk)
    }
    const buffer = Buffer.concat(chunks)

    if (buffer.length > MAX_SIZE) {
      throw new BadRequestException('文件大小不能超过 10MB')
    }

    const url = await this.uploadService.uploadFile(
      buffer,
      data.filename,
      data.mimetype,
      'images',
    )

    return { url }
  }
}
