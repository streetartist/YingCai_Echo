import { useState } from 'react'
import { View, Text, ScrollView, Textarea } from '@tarojs/components'
import Taro from '@tarojs/taro'
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query'
import { treeHoleApi } from '../../../services/tree-hole.service'
import type { TreeHolePost } from '@yingcai/shared-types'
import './index.scss'

export default function TreeHolePage() {
  const [showEditor, setShowEditor] = useState(false)
  const [content, setContent] = useState('')
  const [isAnonymous, setIsAnonymous] = useState(true)
  const queryClient = useQueryClient()

  const { data, isLoading } = useQuery({
    queryKey: ['tree-hole'],
    queryFn: () => treeHoleApi.list({ pageSize: 30 }),
  })

  const createMutation = useMutation({
    mutationFn: () => treeHoleApi.create({ content: content.trim(), isAnonymous }),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['tree-hole'] })
      setContent('')
      setShowEditor(false)
      Taro.showToast({ title: '已发送至深处', icon: 'success' })
    },
    onError: (e: Error) => {
      Taro.showToast({ title: e.message, icon: 'none' })
    },
  })

  const handleSubmit = () => {
    if (!content.trim()) return
    createMutation.mutate()
  }

  return (
    <View className='hole-page'>
      <View className='hole-bg-elements' />
      
      <View className='hole-header'>
        <Text className='hole-title'>树洞</Text>
        <Text className='hole-subtitle'>这里很安全，说出你的心里话</Text>
      </View>

      <ScrollView scrollY className='hole-scroll'>
        <View className='hole-list-container'>
          {isLoading && (
            <View className='hole-loading'><Text>寻找共鸣中...</Text></View>
          )}

          {data?.items.map((post) => (
            <HoleCard key={post.id} post={post} />
          ))}

          {!isLoading && data?.items.length === 0 && (
            <View className='hole-empty'>
              <Text>夜色正浓{"\n"}还没人在这里留下秘密</Text>
            </View>
          )}
        </View>
      </ScrollView>

      {/* 发帖浮层 */}
      {showEditor ? (
        <View className='hole-editor'>
          <Textarea
            className='hole-editor-input'
            value={content}
            onInput={(e) => setContent(e.detail.value)}
            placeholder='此刻的心情是...'
            maxlength={2000}
            autoHeight
          />
          <View className='hole-editor-footer'>
            <View className='hole-anon-toggle' onClick={() => setIsAnonymous(!isAnonymous)}>
              <Text className={isAnonymous ? 'anon-on' : 'anon-off'}>
                {isAnonymous ? '· 匿名发送' : '· 实名分享'}
              </Text>
            </View>
            <View className='hole-editor-actions'>
              <View className='hole-editor-cancel' onClick={() => { setShowEditor(false); setContent('') }}>
                <Text>取消</Text>
              </View>
              <View className='hole-editor-submit' onClick={handleSubmit}>
                <Text>{createMutation.isLoading ? '发送中' : '发送'}</Text>
              </View>
            </View>
          </View>
        </View>
      ) : (
        <View className='hole-fab' onClick={() => setShowEditor(true)}>
          <Text className='hole-fab-text'>倾诉心声</Text>
        </View>
      )}
    </View>
  )
}

function HoleCard({ post }: { post: TreeHolePost }) {
  return (
    <View className='hole-card'>
      <View className='hole-card-author'>
        <View className='hole-avatar-placeholder'>
          <Text>{post.isAnonymous ? '匿' : post.author.nickname[0]}</Text>
        </View>
        <View>
          <Text className='hole-author-name'>
            {post.isAnonymous ? '某个有趣的灵魂' : post.author.nickname}
          </Text>
          <Text className='hole-time'>
            {new Date(post.createdAt).toLocaleDateString('zh-CN')}
          </Text>
        </View>
      </View>
      <Text className='hole-content'>{post.content}</Text>
      <View className='hole-card-footer'>
        <Text className='hole-stat'>💬 {post.commentCount}</Text>
        <Text className='hole-stat'>❤️ {post.likeCount}</Text>
      </View>
    </View>
  )
}