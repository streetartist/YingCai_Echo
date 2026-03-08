import { View, Text, ScrollView, Image } from '@tarojs/components'
import Taro from '@tarojs/taro'
import { useQuery } from '@tanstack/react-query'
import { activityApi } from '../../services/activity.service'
import type { Activity } from '@yingcai/shared-types'
import './index.scss'

const TYPE_LABEL: Record<string, string> = {
  MEAL: '约饭',
  SPORT: '运动',
  RUNNING: '跑步',
  STUDY: '学习',
  OTHER: '其他',
}

const STATUS_LABEL: Record<string, { text: string; color: string }> = {
  OPEN: { text: '报名中', color: '#00C48C' },
  FULL: { text: '已满员', color: '#FF9800' },
  CLOSED: { text: '已结束', color: '#AEAEB2' },
  CANCELLED: { text: '已取消', color: '#FF3B30' },
}

export default function ActivityListPage() {
  const { data, isLoading } = useQuery({
    queryKey: ['activities'],
    queryFn: () => activityApi.list({ pageSize: 30 }),
  })

  const goCreate = () => Taro.navigateTo({ url: '/subpackages/activity/create' })
  const goDetail = (id: number) => Taro.navigateTo({ url: `/subpackages/activity/detail?id=${id}` })

  return (
    <View className='act-page'>
      <View className='act-header'>
        <Text className='act-title'>活动广场</Text>
        <View className='act-create-btn' onClick={goCreate}>
          <Text>发起活动</Text>
        </View>
      </View>

      <ScrollView scrollY className='act-scroll'>
        <View className='act-list-container'>
          {isLoading && <View className='act-loading'><Text>正在搜寻精彩活动...</Text></View>}

          {data?.items.map((a) => (
            <ActivityCard key={a.id} activity={a} onPress={() => goDetail(a.id)} />
          ))}

          {!isLoading && data?.items.length === 0 && (
            <View className='act-empty'>
              <Text>广场空荡荡{"\n"}来发起第一个有趣的活动吧</Text>
            </View>
          )}
        </View>
      </ScrollView>
    </View>
  )
}

function ActivityCard({ activity: a, onPress }: { activity: Activity; onPress: () => void }) {
  const statusInfo = STATUS_LABEL[a.status] ?? STATUS_LABEL.OPEN
  const startDate = new Date(a.startTime)

  return (
    <View className='act-card' onClick={onPress}>
      {a.coverImage && (
        <Image className='act-card-cover' src={a.coverImage} mode='aspectFill' />
      )}
      <View className='act-card-body'>
        <View className='act-card-top'>
          <Text className='act-type-badge'>{TYPE_LABEL[a.type] ?? a.type}</Text>
          <Text className='act-status' style={{ color: statusInfo.color }}>{statusInfo.text}</Text>
        </View>
        <Text className='act-card-title'>{a.title}</Text>
        <View className='act-card-meta'>
          <Text className='act-meta-item'>
            📅 {startDate.toLocaleDateString('zh-CN')} {startDate.toLocaleTimeString('zh-CN', { hour: '2-digit', minute: '2-digit' })}
          </Text>
          {a.location && <Text className='act-meta-item'>📍 {a.location}</Text>}
        </View>
        <View className='act-card-footer'>
          <Text className='act-organizer'>{a.organizer.nickname} 发起</Text>
          <Text className='act-count'>
            <Text style={{ fontSize: '32px' }}>{a.currentCount}</Text>
            {a.maxParticipants ? ` / ${a.maxParticipants}` : ''} 人参与
          </Text>
        </View>
        {a.isJoined && <Text className='act-joined-badge'>已报名</Text>}
      </View>
    </View>
  )
}