import { View, Text, Image, ScrollView } from '@tarojs/components'
import Taro, { useRouter } from '@tarojs/taro'
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query'
import { activityApi } from '../../services/activity.service'
import './detail.scss'

const TYPE_LABEL: Record<string, string> = {
  MEAL: '🍜 约饭', SPORT: '⛹️ 运动', RUNNING: '🏃 跑步',
  STUDY: '📚 学习', OTHER: '🎉 其他',
}

export default function ActivityDetailPage() {
  const router = useRouter()
  const actId = Number(router.params.id)
  const queryClient = useQueryClient()

  const { data: activity, isLoading } = useQuery({
    queryKey: ['activity', actId],
    queryFn: () => activityApi.detail(actId),
    enabled: !!actId,
  })

  const joinMutation = useMutation({
    mutationFn: () =>
      activity?.isJoined ? activityApi.leave(actId) : activityApi.join(actId),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['activity', actId] })
      queryClient.invalidateQueries({ queryKey: ['activities'] })
    },
    onError: (e: Error) => {
      Taro.showToast({ title: e.message, icon: 'error' })
    },
  })

  if (isLoading || !activity) {
    return <View className='act-detail-loading'><Text>加载中...</Text></View>
  }

  const startDate = new Date(activity.startTime)
  const isFull = activity.status === 'FULL'
  const canJoin = activity.status === 'OPEN' || activity.isJoined

  return (
    <View className='act-detail-page'>
      <ScrollView scrollY className='act-detail-scroll'>
        {activity.coverImage && (
          <Image className='act-detail-cover' src={activity.coverImage} mode='aspectFill' />
        )}

        <View className='act-detail-body'>
          <View className='act-detail-header'>
            <Text className='act-detail-type'>{TYPE_LABEL[activity.type] ?? activity.type}</Text>
            <Text className='act-detail-title'>{activity.title}</Text>
          </View>

          <View className='act-detail-meta'>
            <View className='act-detail-row'>
              <Text className='act-detail-label'>时间</Text>
              <Text className='act-detail-value'>
                {startDate.toLocaleDateString('zh-CN')} {startDate.toLocaleTimeString('zh-CN', { hour: '2-digit', minute: '2-digit' })}
              </Text>
            </View>
            {activity.location && (
              <View className='act-detail-row'>
                <Text className='act-detail-label'>地点</Text>
                <Text className='act-detail-value'>{activity.location}</Text>
              </View>
            )}
            <View className='act-detail-row'>
              <Text className='act-detail-label'>人数</Text>
              <Text className='act-detail-value'>
                {activity.currentCount}
                {activity.maxParticipants ? ` / ${activity.maxParticipants}` : ''} 人
                {isFull && <Text style={{ color: '#FF9800' }}>（已满）</Text>}
              </Text>
            </View>
            <View className='act-detail-row'>
              <Text className='act-detail-label'>发起人</Text>
              <Text className='act-detail-value'>{activity.organizer.nickname}</Text>
            </View>
          </View>

          <View className='act-detail-desc'>
            <Text className='act-detail-desc-title'>活动详情</Text>
            <Text className='act-detail-desc-text'>{activity.description}</Text>
          </View>
        </View>

        <View style={{ height: '160px' }} />
      </ScrollView>

      {canJoin && (
        <View className='act-detail-footer'>
          <View
            className={`act-join-btn ${activity.isJoined ? 'act-join-btn--leave' : ''} ${isFull && !activity.isJoined ? 'act-join-btn--disabled' : ''}`}
            onClick={() => !joinMutation.isLoading && joinMutation.mutate()}
          >
            <Text>
              {joinMutation.isLoading
                ? '处理中...'
                : activity.isJoined
                ? '取消报名'
                : isFull
                ? '已满员'
                : '立即报名'}
            </Text>
          </View>
        </View>
      )}
    </View>
  )
}
