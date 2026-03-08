import { useState } from 'react'
import { View, Text } from '@tarojs/components'
import Taro from '@tarojs/taro'
import { useQuery } from '@tanstack/react-query'
import { diaryApi } from '../../../services/diary.service'
import type { ClassDiarySummary } from '@yingcai/shared-types'
import './index.scss'

export default function DiaryListPage() {
  const [keyword] = useState('')

  const { data, isLoading } = useQuery({
    queryKey: ['diaries', keyword],
    queryFn: () => diaryApi.list({ keyword, pageSize: 20 }),
  })

  const handleCreate = () => {
    Taro.navigateTo({ url: '/subpackages/content/diary/create' })
  }

  const handleDetail = (id: number) => {
    Taro.navigateTo({ url: `/subpackages/content/diary/detail?id=${id}` })
  }

  if (isLoading) {
    return (
      <View className='diary-loading'>
        <Text>正在加载精彩内容...</Text>
      </View>
    )
  }

  return (
    <View className='diary-page'>
      {/* 顶部操作区 */}
      <View className='diary-header'>
        <View className='diary-title-wrap'>
          <Text className='diary-title'>班级日志</Text>
          <Text className='diary-subtitle'>记录属于我们的每一刻</Text>
        </View>
        <View className='diary-create-btn' onClick={handleCreate}>
          <Text>发起主题</Text>
        </View>
      </View>

      {/* 日志列表 */}
      <View className='diary-list'>
        {data?.items.map((diary) => (
          <DiaryCard key={diary.id} diary={diary} onPress={() => handleDetail(diary.id)} />
        ))}

        {data?.items.length === 0 && (
          <View className='diary-empty'>
            <Text>还没有日志主题{"\n"}快来发起第一个属于班级的记忆吧</Text>
          </View>
        )}
      </View>
    </View>
  )
}

function DiaryCard({
  diary,
  onPress,
}: {
  diary: ClassDiarySummary
  onPress: () => void
}) {
  const isClosed = diary.status === 'CLOSED'
  const statusLabel = isClosed ? '已封楼' : '正在共创'
  const statusBg = isClosed ? '#F2F2F7' : 'rgba(74, 114, 255, 0.1)'
  const statusColor = isClosed ? '#8E8E93' : '#4A72FF'

  return (
    <View className='diary-card' onClick={onPress}>
      {/* 封面图 */}
      {diary.coverImage && (
        <View
          className='diary-card-cover'
          style={{ backgroundImage: `url(${diary.coverImage})` }}
        />
      )}

      <View className='diary-card-body'>
        {/* 标题行 */}
        <View className='diary-card-title-row'>
          <Text className='diary-card-title'>{diary.title}</Text>
          <Text className='diary-card-status' style={{ background: statusBg, color: statusColor }}>
            {statusLabel}
          </Text>
        </View>

        {/* 描述 */}
        {diary.description && (
          <Text className='diary-card-desc'>
            {diary.description}
          </Text>
        )}

        {/* 标签 */}
        {diary.tags.length > 0 && (
          <View className='diary-card-tags'>
            {diary.tags.map((tag) => (
              <Text key={tag} className='diary-card-tag'>
                #{tag}
              </Text>
            ))}
          </View>
        )}

        {/* 底部信息 */}
        <View className='diary-card-footer'>
          <View className='diary-card-info'>
            <Text style={{ fontWeight: 600, color: '#1C1C1E' }}>{diary.floorCount}</Text>
            <Text>楼层</Text>
            <Text style={{ margin: '0 4px', color: '#E5E5EA' }}>•</Text>
            <Text>{diary.creator.nickname}</Text>
          </View>
          <Text className='diary-card-view'>{diary.viewCount} 阅读</Text>
        </View>
      </View>
    </View>
  )
}