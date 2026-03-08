import { View, Text, Image, ScrollView } from '@tarojs/components'
import { useQuery } from '@tanstack/react-query'
import { http } from '../../services/request'
import './index.scss'

interface ClassCulture {
  className: string
  slogan?: string
  emblemUrl?: string
  flagUrl?: string
  introduction?: string
  foundedAt?: string
}

export default function CulturePage() {
  const { data: culture, isLoading } = useQuery({
    queryKey: ['class-culture'],
    queryFn: () => http.get<ClassCulture>('/culture'),
  })

  if (isLoading) {
    return <View className='culture-loading'><Text>正在奏响班级乐章...</Text></View>
  }

  if (!culture) {
    return (
      <View className='culture-empty'>
        <Text>班级精神待由你我共同谱写</Text>
      </View>
    )
  }

  return (
    <View className='culture-page'>
      {/* 班名头部 */}
      <View className='culture-hero'>
        <Text className='culture-class-name'>{culture.className}</Text>
        {culture.slogan && (
          <Text className='culture-slogan'>“{culture.slogan}”</Text>
        )}
        {culture.foundedAt && (
          <Text className='culture-founded'>
            Established · {new Date(culture.foundedAt).getFullYear()}
          </Text>
        )}
      </View>

      <ScrollView scrollY className='culture-scroll'>
        {/* 班徽 & 班旗 */}
        {(culture.emblemUrl || culture.flagUrl) && (
          <View className='culture-emblems'>
            {culture.emblemUrl && (
              <View className='culture-emblem-item'>
                <Image className='culture-emblem-img' src={culture.emblemUrl} mode='aspectFit' />
                <Text className='culture-emblem-label'>Class Emblem</Text>
              </View>
            )}
            {culture.flagUrl && (
              <View className='culture-emblem-item'>
                <Image className='culture-emblem-img' src={culture.flagUrl} mode='aspectFit' />
                <Text className='culture-emblem-label'>Class Flag</Text>
              </View>
            )}
          </View>
        )}

        {/* 班级简介 */}
        {culture.introduction && (
          <View className='culture-intro'>
            <Text className='culture-intro-title'>班级简介</Text>
            <Text className='culture-intro-text'>{culture.introduction}</Text>
          </View>
        )}

        <View style={{ height: '80px' }} />
      </ScrollView>
    </View>
  )
}