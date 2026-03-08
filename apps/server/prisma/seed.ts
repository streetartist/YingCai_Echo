import { PrismaClient } from '@prisma/client'
import * as bcrypt from 'bcrypt'

const prisma = new PrismaClient()

async function main() {
  // ─── 超级管理员 ────────────────────────────────────────────
  const passwordHash = await bcrypt.hash('Wenjiaxian@88', 10)

  const admin = await prisma.user.upsert({
    where: { username: 'admin' },
    update: {},
    create: {
      username: 'admin',
      passwordHash,
      nickname: '超级管理员',
      role: 'SUPER_ADMIN',
      approvalStatus: 'APPROVED',
      isActive: true,
      profile: { create: {} },
    },
  })

  console.log('✅ 超级管理员已创建:', admin.username)

  // ─── 班级文化（默认记录）─────────────────────────────────
  const existing = await prisma.classCulture.findFirst()
  if (!existing) {
    await prisma.classCulture.create({
      data: {
        className: '英才班',
        slogan: 'For You. — With You. — Together',
        introduction: '这里是英才班的班级社区，记录我们共同走过的每一段旅程。',
      },
    })
    console.log('✅ 班级文化默认记录已创建')
  }

  // ─── 示例邀请码 ──────────────────────────────────────────
  const sampleCodes = ['YINGCAI01', 'YINGCAI02', 'YINGCAI03', 'WELCOME88']
  for (const code of sampleCodes) {
    const exists = await prisma.inviteCode.findUnique({ where: { code } })
    if (!exists) {
      await prisma.inviteCode.create({
        data: { code, createdById: admin.id, isActive: true },
      })
    }
  }
  console.log('✅ 示例邀请码已创建:', sampleCodes.join(', '))

  // ─── 系统配置默认值 ───────────────────────────────────────
  await prisma.systemConfig.upsert({
    where: { key: 'review_strictness' },
    update: {},
    create: {
      key: 'review_strictness',
      value: '"normal"',
      updatedById: admin.id,
    },
  })

  await prisma.systemConfig.upsert({
    where: { key: 'invite_code_required' },
    update: {},
    create: {
      key: 'invite_code_required',
      value: 'true',
      updatedById: admin.id,
    },
  })

  console.log('✅ 系统配置默认值已设置')
  console.log('\n🎉 Seed 完成！')
  console.log('   管理员账号: admin')
  console.log('   管理员密码: Wenjiaxian@88')
  console.log('   示例邀请码:', sampleCodes[0])
}

main()
  .catch((e) => {
    console.error(e)
    process.exit(1)
  })
  .finally(() => prisma.$disconnect())
