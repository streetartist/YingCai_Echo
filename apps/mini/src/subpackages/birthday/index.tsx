import { View, Text, ScrollView, Image } from '@tarojs/components'
import Taro from '@tarojs/taro'
import { useQuery } from '@tanstack/react-query'
import { http } from '../../services/request'
import './index.scss'

interface BirthdayUser {
  user: { id: number; nickname: string; avatarUrl?: string }
  birthday: string
  daysUntil: number
}

export default function BirthdayPage() {
  const { data: birthdays, isLoading } = useQuery({
    queryKey: ['birthdays'],
    queryFn: () => http.get<BirthdayUser[]>('/birthday/upcoming'),
  })

  const today = new Date()

  const todayBirthdays = birthdays?.filter((b) => b.daysUntil === 0) ?? []
  const upcoming = birthdays?.filter((b) => b.daysUntil > 0) ?? []

  const goWish = (userId: number, name: string) => {
    Taro.navigateTo({ url: `/subpackages/birthday/wish?userId=${userId}&name=${encodeURIComponent(name)}` })
  }

  return (
    <View className='bday-page'>
      <View className='bday-header'>
        <Text className='bday-title'>生日墙</Text>
        <Text className='bday-subtitle'>今天是 {today.toLocaleDateString('zh-CN', { month: 'long', day: 'numeric' })}</Text>
      </View>

      <ScrollView scrollY className='bday-scroll'>
        {isLoading && <View className='bday-state'><Text>正在搜寻小寿星...</Text></View>}

        {todayBirthdays.length > 0 && (
          <View className='bday-section'>
            <Text className='bday-section-title'>今日寿星</Text>
            {todayBirthdays.map((b) => (
              <BirthdayCard
                key={b.user.id}
                item={b}
                isToday
                onWish={() => goWish(b.user.id, b.user.nickname)}
              />
            ))}
          </View>
        )}

        {upcoming.length > 0 && (
          <View className='bday-section'>
            <Text className='bday-section-title'>即将到来</Text>
            {upcoming.map((b) => (
              <BirthdayCard
                key={b.user.id}
                item={b}
                isToday={false}
                onWish={() => goWish(b.user.id, b.user.nickname)}
              />
            ))}
          </View>
        )}

        {!isLoading && todayBirthdays.length === 0 && upcoming.length === 0 && (
          <View className='bday-state'>
            <Text>近期暂无生日{"\n"}每一天都值得庆祝</Text>
          </View>
        )}

        <View style={{ height: '40px' }} />
      </ScrollView>
    </View>
  )
}

function BirthdayCard({
  item,
  isToday,
  onWish,
}: {
  item: BirthdayUser
  isToday: boolean
  onWish: () => void
}) {
  return (
    <View className={`bday-card ${isToday ? 'bday-card--today' : ''}`}>
      <View className='bday-card-left'>
        {item.user.avatarUrl ? (
          <Image className='bday-avatar' src={item.user.avatarUrl} mode='aspectFill' />
        ) : (
          <View className='bday-avatar-placeholder'>
            <Text>{item.user.nickname[0]}</Text>
          </View>
        )}
        <View>
          <Text className='bday-name'>{item.user.nickname}</Text>
          <Text className='bday-days'>
            {isToday ? '🎉 生日快乐！' : `${item.daysUntil} 天后`}
          </Text>
        </View>
      </View>
      <View className='bday-wish-btn' onClick={onWish}>
        <Text>{isToday ? '送祝福' : '提前祝'}</Text>
      </View>
    </View>
  )
}