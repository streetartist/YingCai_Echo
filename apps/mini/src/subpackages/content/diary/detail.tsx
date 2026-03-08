import { useState } from 'react'
import { View, Text, Image, Textarea, ScrollView } from '@tarojs/components'
import Taro, { useRouter } from '@tarojs/taro'
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query'
import { diaryApi } from '../../../services/diary.service'
import { interactionApi } from '../../../services/interaction.service'
import type { DiaryFloor } from '@yingcai/shared-types'
import './detail.scss'

export default function DiaryDetailPage() {
  const router = useRouter()
  const diaryId = Number(router.params.id)
  const queryClient = useQueryClient()

  const [floorContent, setFloorContent] = useState('')
  const [showEditor, setShowEditor] = useState(false)

  const { data: diary, isLoading } = useQuery({
    queryKey: ['diary', diaryId],
    queryFn: () => diaryApi.detail(diaryId),
    enabled: !!diaryId,
  })

  const addFloorMutation = useMutation({
    mutationFn: (content: string) => diaryApi.addFloor(diaryId, { content }),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['diary', diaryId] })
      setFloorContent('')
      setShowEditor(false)
      Taro.showToast({ title: '已提交审核', icon: 'success' })
    },
    onError: (e: Error) => {
      Taro.showToast({ title: e.message, icon: 'error' })
    },
  })

  const handleSubmitFloor = () => {
    if (!floorContent.trim()) {
      Taro.showToast({ title: '说点什么吧', icon: 'none' })
      return
    }
    addFloorMutation.mutate(floorContent.trim())
  }

  if (isLoading || !diary) {
    return (
      <View className='detail-loading'>
        <Text>正在加载主题...</Text>
      </View>
    )
  }

  const isOpen = diary.status === 'OPEN'

  return (
    <View className='detail-page'>
      <ScrollView scrollY className='detail-scroll'>
        {/* 日志头部 */}
        <View className='detail-header'>
          {diary.coverImage && (
            <Image className='detail-cover' src={diary.coverImage} mode='aspectFill' />
          )}
          <View className='detail-meta'>
            <Text className='detail-title'>{diary.title}</Text>
            {diary.description && (
              <Text className='detail-desc'>{diary.description}</Text>
            )}
            <View className='detail-stats'>
              <Text className='detail-stat'>
                <Text style={{ fontWeight: 700, color: '#1C1C1E' }}>{diary.floorCount}</Text> 层回响
              </Text>
              <Text className='detail-stat'>{diary.viewCount} 阅读</Text>
              <Text
                className='detail-status'
                style={{ color: isOpen ? '#4A72FF' : '#8E8E93' }}
              >
                {isOpen ? '· 正在共创' : '· 已封存'}
              </Text>
            </View>
            {diary.tags.length > 0 && (
              <View className='detail-tags'>
                {diary.tags.map((tag) => (
                  <Text key={tag} className='detail-tag'>#{tag}</Text>
                ))}
              </View>
            )}
          </View>
        </View>

        {/* 楼层列表 */}
        <View className='floor-list'>
          {diary.floors.map((floor) => (
            <FloorItem key={floor.id} floor={floor} diaryId={diaryId} />
          ))}

          {diary.floors.length === 0 && (
            <View className='floor-empty'>
              <Text>虚位以待{"\n"}期待你的第一声回响</Text>
            </View>
          )}
        </View>

        {/* 添加楼层区域 */}
        {isOpen && (
          <View className='floor-add-area'>
            {!showEditor ? (
              <View className='floor-add-btn' onClick={() => setShowEditor(true)}>
                <Text>参与共创</Text>
              </View>
            ) : (
              <View className='floor-editor'>
                <Text className='floor-editor-hint'>
                  回应主题 · 第 {diary.floorCount + 1} 楼
                </Text>
                <Textarea
                  className='floor-editor-input'
                  value={floorContent}
                  onInput={(e) => setFloorContent(e.detail.value)}
                  placeholder='分享你的所见、所闻、所想...'
                  maxlength={5000}
                  autoHeight
                />
                <View className='floor-editor-actions'>
                  <View
                    className='floor-editor-cancel'
                    onClick={() => { setShowEditor(false); setFloorContent('') }}
                  >
                    <Text>取消</Text>
                  </View>
                  <View
                    className='floor-editor-submit'
                    onClick={handleSubmitFloor}
                  >
                    <Text>{addFloorMutation.isLoading ? '发送中' : '发送回响'}</Text>
                  </View>
                </View>
              </View>
            )}
          </View>
        )}
      </ScrollView>
    </View>
  )
}

function FloorItem({ floor, diaryId }: { floor: DiaryFloor; diaryId: number }) {
  const queryClient = useQueryClient()

  const likeMutation = useMutation({
    mutationFn: () =>
      floor.isLiked
        ? interactionApi.unlike({ targetType: 'FLOOR', floorId: floor.id })
        : interactionApi.like({ targetType: 'FLOOR', floorId: floor.id }),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['diary', diaryId] })
    },
  })

  return (
    <View className='floor-item'>
      <View className='floor-badge'>
        <Text className='floor-number'>{floor.floorNumber}F</Text>
      </View>

      <View className='floor-author'>
        {floor.author.avatarUrl ? (
          <Image className='floor-avatar' src={floor.author.avatarUrl} mode='aspectFill' />
        ) : (
          <View className='floor-avatar-placeholder'>
            <Text>{floor.author.nickname[0]}</Text>
          </View>
        )}
        <View className='floor-author-info'>
          <Text className='floor-author-name'>{floor.author.nickname}</Text>
          <Text className='floor-time'>
            {new Date(floor.publishedAt ?? floor.createdAt).toLocaleDateString('zh-CN')}
          </Text>
        </View>
      </View>

      <Text className='floor-text'>{floor.content}</Text>

      {floor.imageUrls.length > 0 && (
        <View className='floor-images'>
          {floor.imageUrls.map((url, idx) => (
            <Image
              key={idx}
              className='floor-image'
              src={url}
              mode='aspectFill'
              onClick={() =>
                Taro.previewImage({ urls: floor.imageUrls, current: url })
              }
            />
          ))}
        </View>
      )}

      <View className='floor-actions'>
        <View
          className={`floor-like ${floor.isLiked ? 'floor-like--active' : ''}`}
          onClick={() => likeMutation.mutate()}
        >
          <Text>{floor.isLiked ? '❤️' : '🤍'}</Text>
          <Text className='floor-like-count'>{floor.likeCount}</Text>
        </View>
      </View>
    </View>
  )
}