import { useState } from 'react'
import { View, Text, Image, ScrollView, Input, Textarea } from '@tarojs/components'
import Taro from '@tarojs/taro'
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query'
import { userApi } from '../../services/user.service'
import './index.scss'

const BASE_URL = process.env.TARO_APP_API_BASE_URL ?? 'https://your-domain.com/api/v1'

async function uploadAvatar(tempFilePath: string): Promise<string> {
  const token = Taro.getStorageSync('yc_access_token')
  return new Promise((resolve, reject) => {
    Taro.uploadFile({
      url: `${BASE_URL}/upload/image`,
      filePath: tempFilePath,
      name: 'file',
      header: { Authorization: `Bearer ${token}` },
      success: (res) => {
        try {
          const data = JSON.parse(res.data)
          if (data.code === 0) resolve(data.data.url)
          else reject(new Error(data.message ?? '上传失败'))
        } catch {
          reject(new Error('上传响应解析失败'))
        }
      },
      fail: () => reject(new Error('头像上传失败')),
    })
  })
}

export default function ProfilePage() {
  const queryClient = useQueryClient()
  const [editing, setEditing] = useState(false)
  const [realName, setRealName] = useState('')
  const [bio, setBio] = useState('')
  const [hometown, setHometown] = useState('')
  const [tagInput, setTagInput] = useState('')
  const [avatarUploading, setAvatarUploading] = useState(false)

  const { data: user, isLoading } = useQuery({
    queryKey: ['me'],
    queryFn: userApi.me,
    onSuccess: (data) => {
      setRealName(data.profile?.realName ?? '')
      setBio(data.profile?.bio ?? '')
      setHometown(data.profile?.hometown ?? '')
      setTagInput((data.profile?.tags ?? []).join('，'))
    },
  })

  const updateMutation = useMutation({
    mutationFn: () =>
      userApi.updateProfile({
        realName,
        bio,
        hometown,
        tags: tagInput
          .split(/[，,]/)
          .map((t) => t.trim())
          .filter(Boolean),
      }),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['me'] })
      setEditing(false)
      Taro.showToast({ title: '已保存', icon: 'success' })
    },
    onError: (e: Error) => {
      Taro.showToast({ title: e.message, icon: 'error' })
    },
  })

  const handleAvatarPress = () => {
    Taro.chooseImage({
      count: 1,
      sizeType: ['compressed'],
      sourceType: ['album', 'camera'],
      success: async ({ tempFilePaths }) => {
        setAvatarUploading(true)
        try {
          const url = await uploadAvatar(tempFilePaths[0])
          await userApi.updateProfile({ avatarUrl: url })
          queryClient.invalidateQueries({ queryKey: ['me'] })
          Taro.showToast({ title: '头像已更新', icon: 'success' })
        } catch (e: unknown) {
          const msg = e instanceof Error ? e.message : '上传失败'
          Taro.showToast({ title: msg, icon: 'error' })
        } finally {
          setAvatarUploading(false)
        }
      },
    })
  }

  if (isLoading || !user) {
    return <View className='profile-loading'><Text>加载中...</Text></View>
  }

  const { profile } = user
  const displayName = profile?.realName || user.nickname
  const roleLabel: Record<string, string> = {
    MEMBER: '成员',
    CLASS_OFFICER: '班委',
    ADMIN_L1: '管理员',
    ADMIN_L2: '高级管理员',
    SUPER_ADMIN: '超级管理员',
  }

  return (
    <View className='profile-page'>
      <ScrollView scrollY className='profile-scroll'>
        {/* 头部 */}
        <View className='profile-hero'>
          <View className='profile-avatar-wrap' onClick={handleAvatarPress}>
            {user.avatarUrl ? (
              <Image className='profile-avatar' src={user.avatarUrl} />
            ) : (
              <View className='profile-avatar-placeholder'>
                <Text>{displayName[0]}</Text>
              </View>
            )}
            <View className='profile-avatar-edit'>
              <Text>{avatarUploading ? '...' : '换'}</Text>
            </View>
          </View>
          <Text className='profile-name'>{displayName}</Text>
          {profile?.realName && user.nickname !== profile.realName && (
            <Text className='profile-wechat-name'>微信名：{user.nickname}</Text>
          )}
          <Text className='profile-role'>{roleLabel[user.role] ?? user.role}</Text>
        </View>

        {/* 简介 */}
        <View className='profile-section'>
          <View className='profile-section-header'>
            <Text className='profile-section-title'>个人资料</Text>
            {!editing && (
              <View className='profile-edit-btn' onClick={() => setEditing(true)}>
                <Text>编辑</Text>
              </View>
            )}
          </View>

          {editing ? (
            <View className='profile-edit-form'>
              <View className='profile-field'>
                <Text className='profile-field-label'>真实姓名</Text>
                <Input
                  className='profile-field-input'
                  value={realName}
                  onInput={(e) => setRealName(e.detail.value)}
                  placeholder='请填写真实姓名'
                  maxlength={20}
                />
              </View>
              <View className='profile-field'>
                <Text className='profile-field-label'>简介</Text>
                <Textarea
                  className='profile-field-input'
                  value={bio}
                  onInput={(e) => setBio(e.detail.value)}
                  placeholder='介绍一下自己...'
                  maxlength={500}
                  autoHeight
                />
              </View>
              <View className='profile-field'>
                <Text className='profile-field-label'>家乡</Text>
                <Input
                  className='profile-field-input'
                  value={hometown}
                  onInput={(e) => setHometown(e.detail.value)}
                  placeholder='你来自哪里？'
                />
              </View>
              <View className='profile-field'>
                <Text className='profile-field-label'>标签（逗号分隔）</Text>
                <Input
                  className='profile-field-input'
                  value={tagInput}
                  onInput={(e) => setTagInput(e.detail.value)}
                  placeholder='摄影，篮球，电影...'
                />
              </View>
              <View className='profile-edit-actions'>
                <View className='profile-cancel-btn' onClick={() => setEditing(false)}>
                  <Text>取消</Text>
                </View>
                <View className='profile-save-btn' onClick={() => updateMutation.mutate()}>
                  <Text>{updateMutation.isLoading ? '保存中...' : '保存'}</Text>
                </View>
              </View>
            </View>
          ) : (
            <View className='profile-info'>
              {!profile?.realName && (
                <View className='profile-realname-tip'>
                  <Text>⚠️ 还未填写真实姓名，点击编辑完善</Text>
                </View>
              )}
              {profile?.bio ? (
                <Text className='profile-bio'>{profile.bio}</Text>
              ) : (
                <Text className='profile-bio profile-bio--empty'>还没有简介，点击编辑添加</Text>
              )}
              {profile?.hometown && (
                <Text className='profile-hometown'>📍 来自 {profile.hometown}</Text>
              )}
              {profile?.tags && profile.tags.length > 0 && (
                <View className='profile-tags'>
                  {profile.tags.map((t) => (
                    <Text key={t} className='profile-tag'>{t}</Text>
                  ))}
                </View>
              )}
            </View>
          )}
        </View>

        {profile?.birthday && (
          <View className='profile-section'>
            <Text className='profile-section-title'>基本信息</Text>
            <View className='profile-info-list'>
              <View className='profile-info-row'>
                <Text className='profile-info-key'>生日</Text>
                <Text className='profile-info-val'>
                  {new Date(profile.birthday).toLocaleDateString('zh-CN', { month: 'long', day: 'numeric' })}
                </Text>
              </View>
            </View>
          </View>
        )}

        <View style={{ height: '60px' }} />
      </ScrollView>
    </View>
  )
}
