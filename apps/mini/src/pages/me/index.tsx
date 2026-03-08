import { View, Text, Image } from '@tarojs/components'
import Taro from '@tarojs/taro'
import { useQuery } from '@tanstack/react-query'
import { useAuthStore } from '../../store/auth.store'
import { userApi } from '../../services/user.service'
import './index.scss'

const ADMIN_ROLES = ['ADMIN_L1', 'ADMIN_L2', 'SUPER_ADMIN', 'CLASS_OFFICER']

export default function MePage() {
  const { isLoggedIn, role, logout } = useAuthStore()

  const { data: user } = useQuery({
    queryKey: ['me'],
    queryFn: userApi.me,
    enabled: isLoggedIn,
  })

  const isAdmin = (user?.role ?? role) && ADMIN_ROLES.includes((user?.role ?? role) as string)

  const handleLogout = () => {
    Taro.showModal({
      title: '退出登录',
      content: '确定要退出当前账号吗？',
      confirmColor: '#FF3B30',
      success: (res) => {
        if (res.confirm) {
          logout()
          Taro.reLaunch({ url: '/pages/me/index' })
        }
      },
    })
  }

  if (!isLoggedIn) {
    return (
      <View className='me-page'>
        <View className='me-login-prompt'>
          <View className='me-login-illustration'>
            <Text>✨</Text>
          </View>
          <Text className='me-login-title'>英才回响</Text>
          <Text className='me-login-desc'>连接彼此，分享美好</Text>
          <View
            className='me-login-btn'
            onClick={() => Taro.navigateTo({ url: '/pages/login/index' })}
          >
            <Text>开启旅程</Text>
          </View>
        </View>
      </View>
    )
  }

  return (
    <View className='me-page'>
      {/* 头部个人信息 */}
      <View className='me-header'>
        <View className='me-avatar-wrap'>
          {user?.avatarUrl ? (
            <Image className='me-avatar' src={user.avatarUrl} mode='aspectFill' />
          ) : (
            <View className='me-avatar-placeholder'>
              <Text>{user?.profile?.realName?.[0] ?? user?.nickname?.[0] ?? '我'}</Text>
            </View>
          )}
        </View>
        <View className='me-info'>
          <Text className='me-name'>{user?.profile?.realName ?? user?.nickname ?? '加载中...'}</Text>
          <Text className='me-role-tag'>{roleLabel(role)}</Text>
        </View>
      </View>

      <View className='me-content'>
        {/* 功能菜单区 */}
        <View className='me-section'>
          <MenuItem
            icon='👤'
            color='#4A72FF'
            label='个人主页'
            onPress={() => Taro.navigateTo({ url: '/subpackages/profile/index' })}
          />
          {isAdmin && (
            <MenuItem
              icon='🛠️'
              color='#8A2BE2'
              label='班级管理'
              onPress={() => Taro.navigateTo({ url: '/subpackages/admin/index' })}
            />
          )}
        </View>

        {/* 退出登录 */}
        <View className='me-section'>
          <MenuItem 
            icon='🚪' 
            color='#FF3B30' 
            label='退出登录' 
            danger 
            onPress={handleLogout} 
          />
        </View>
      </View>
    </View>
  )
}

function MenuItem({
  icon,
  label,
  color,
  danger,
  onPress,
}: {
  icon: string
  label: string
  color: string
  danger?: boolean
  onPress: () => void
}) {
  return (
    <View className='me-menu-item' onClick={onPress}>
      <View className='me-menu-icon-wrap' style={{ background: `${color}1A` }}>
        <Text className='me-menu-icon'>{icon}</Text>
      </View>
      <Text
        className='me-menu-label'
        style={{ color: danger ? '#FF3B30' : '#1C1C1E' }}
      >
        {label}
      </Text>
      <Text className='me-menu-arrow'>›</Text>
    </View>
  )
}

function roleLabel(role: string | null) {
  const map: Record<string, string> = {
    MEMBER: '正式成员',
    CLASS_OFFICER: '班委',
    ADMIN_L1: '管理员',
    ADMIN_L2: '高级管理员',
    SUPER_ADMIN: '超级管理员',
  }
  return role ? (map[role] ?? role) : ''
}