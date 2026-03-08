import { View, Text } from '@tarojs/components'
import Taro from '@tarojs/taro'
import './index.scss'

const MODULES = [
  { label: '班级日志', icon: '📖', path: '/subpackages/content/diary/index', desc: '记录精彩点滴', color: '#4A72FF' },
  { label: '树洞', icon: '🌳', path: '/subpackages/content/tree-hole/index', desc: '匿名倾诉心声', color: '#00C48C' },
  { label: '活动广场', icon: '🏃', path: '/subpackages/activity/index', desc: '发现趣味活动', color: '#FF7D00' },
  { label: '生日墙', icon: '🎂', path: '/subpackages/birthday/index', desc: '铭记每个降临', color: '#FF5C93' },
  { label: '讨论区', icon: '💬', path: '/subpackages/content/discussion/index', desc: '畅所欲言分享', color: '#8A2BE2' },
  { label: '班级文化', icon: '🎖️', path: '/subpackages/culture/index', desc: '传承班级精神', color: '#FFB800' },
]

export default function HomePage() {
  const navigate = (path: string) => Taro.navigateTo({ url: path })

  const getGreeting = () => {
    const hour = new Date().getHours()
    if (hour < 6) return '夜深了'
    if (hour < 9) return '早上好'
    if (hour < 12) return '上午好'
    if (hour < 14) return '中午好'
    if (hour < 18) return '下午好'
    return '晚上好'
  }

  return (
    <View className='home-page'>
      {/* 顶部 Header */}
      <View className='home-header'>
        <Text className='home-greeting'>{getGreeting()}，同学</Text>
        <Text className='home-slogan-main'>英才回响</Text>
      </View>

      {/* 模块列表 */}
      <View className='home-content'>
        <View className='home-grid'>
          {MODULES.map((m) => (
            <View key={m.label} className='home-grid-item' onClick={() => navigate(m.path)}>
              <View className='home-grid-icon-wrap' style={{ background: `${m.color}14` }}>
                <Text className='home-grid-icon'>{m.icon}</Text>
              </View>
              <Text className='home-grid-label'>{m.label}</Text>
              <Text className='home-grid-desc'>{m.desc}</Text>
            </View>
          ))}
        </View>
      </View>
    </View>
  )
}