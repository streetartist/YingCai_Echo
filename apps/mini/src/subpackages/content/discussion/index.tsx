import { useState } from 'react'
import { View, Text, Input, ScrollView } from '@tarojs/components'
import Taro from '@tarojs/taro'
import { useQuery } from '@tanstack/react-query'
import { discussionApi } from '../../../services/discussion.service'
import type { Discussion } from '@yingcai/shared-types'
import './index.scss'

export default function DiscussionPage() {
  const [keyword, setKeyword] = useState('')
  const [searchText, setSearchText] = useState('')

  const { data, isLoading } = useQuery({
    queryKey: ['discussions', keyword],
    queryFn: () => discussionApi.list({ keyword, pageSize: 30 }),
  })

  const handleSearch = () => setKeyword(searchText)

  const goCreate = () => {
    Taro.navigateTo({ url: '/subpackages/content/discussion/create' })
  }

  const goDetail = (id: number) => {
    Taro.navigateTo({ url: `/subpackages/content/discussion/detail?id=${id}` })
  }

  return (
    <View className='disc-page'>
      <View className='disc-header'>
        <Text className='disc-title'>讨论区</Text>
        <View className='disc-create-btn' onClick={goCreate}>
          <Text>发起话题</Text>
        </View>
      </View>

      <View className='disc-search-wrap'>
        <View className='disc-search-bar'>
          <Input
            className='disc-search-input'
            value={searchText}
            onInput={(e) => setSearchText(e.detail.value)}
            onConfirm={handleSearch}
            placeholder='搜索你感兴趣的话题...'
          />
        </View>
      </View>

      <ScrollView scrollY className='disc-scroll'>
        <View className='disc-list-container'>
          {isLoading && (
            <View className='disc-loading'><Text>正在搜寻话题...</Text></View>
          )}

          {data?.items.map((d) => (
            <DiscCard key={d.id} item={d} onPress={() => goDetail(d.id)} />
          ))}

          {!isLoading && data?.items.length === 0 && (
            <View className='disc-empty'><Text>这里空空如也{"\n"}来开启第一个热门话题吧</Text></View>
          )}
        </View>
      </ScrollView>
    </View>
  )
}

function DiscCard({ item, onPress }: { item: Discussion; onPress: () => void }) {
  return (
    <View className={`disc-card ${item.isPinned ? 'disc-card--pinned' : ''}`} onClick={onPress}>
      {item.isPinned && <Text className='disc-pin-tag'>置顶话题</Text>}
      <Text className='disc-card-title'>{item.title}</Text>
      {item.tags.length > 0 && (
        <View className='disc-tags'>
          {item.tags.map((t) => (
            <Text key={t} className='disc-tag'>#{t}</Text>
          ))}
        </View>
      )}
      <View className='disc-card-footer'>
        <Text className='disc-author'>{item.author.nickname}</Text>
        <Text className='disc-stat'>💬 {item.commentCount}  ·  ❤️ {item.likeCount}</Text>
      </View>
    </View>
  )
}