import { useState } from 'react'
import { View, Text, Button } from '@tarojs/components'
import Taro from '@tarojs/taro'
import { http } from '../../services/request'
import { useAuthStore } from '../../store/auth.store'
import type { LoginResponse, ApprovalStatus, Role } from '@yingcai/shared-types'
import './index.scss'

export default function LoginPage() {
  const [loading, setLoading] = useState(false)
  const { setTokens, setUserInfo, approvalStatus, isLoggedIn } = useAuthStore()

  const handleLogin = async () => {
    setLoading(true)
    try {
      let nickname = '同学'
      let avatarUrl = ''
      try {
        const profileRes = await Taro.getUserProfile({ desc: '用于完善班级成员信息' })
        nickname = profileRes.userInfo.nickName
        avatarUrl = profileRes.userInfo.avatarUrl
      } catch {
        // 用户拒绝或不支持，使用默认值继续登录
      }

      const { code } = await Taro.login()

      const res = await http.post<LoginResponse>('/auth/login', {
        code,
        nickname,
        avatarUrl,
      })

      setTokens(res.accessToken, res.refreshToken)
      setUserInfo(res.userId, res.role as Role, res.approvalStatus as ApprovalStatus)
      Taro.showToast({ title: '登录成功', icon: 'success' })

      if (res.approvalStatus === 'PENDING') {
        Taro.showModal({
          title: '等待审核',
          content: '你的账号正在等待管理员审核，审核通过后即可使用全部功能',
          showCancel: false,
        })
      } else if (res.approvalStatus === 'APPROVED') {
        Taro.switchTab({ url: '/pages/home/index' })
      } else {
        Taro.showModal({
          title: '审核未通过',
          content: '你的加入申请未通过，请联系班级管理员',
          showCancel: false,
        })
      }
    } catch (e) {
      console.error(e)
    } finally {
      setLoading(false)
    }
  }

  if (isLoggedIn && approvalStatus === 'PENDING') {
    return (
      <View className='login-page'>
        <View className='login-bg-mesh' />
        <View className='login-content'>
          <View className='login-waiting'>
            <Text className='login-waiting-icon'>⏳</Text>
            <Text className='login-waiting-title'>等待审核中</Text>
            <Text className='login-waiting-desc'>
              你的加入申请已提交，请耐心等待班级管理员审核
            </Text>
          </View>
        </View>
      </View>
    )
  }

  return (
    <View className='login-page'>
      <View className='login-bg-mesh' />
      
      <View className='login-content'>
        <View className='login-hero'>
          <View className='login-logo'>
            <Text>✨</Text>
          </View>
          <Text className='login-title'>英才回响</Text>
          <Text className='login-subtitle'>To see · To connect</Text>
        </View>

        <View className='login-footer'>
          <Button
            className='login-btn'
            loading={loading}
            onClick={handleLogin}
          >
            微信一键登录
          </Button>
          <Text className='login-tip'>登录即视为同意用户协议和隐私政策</Text>
        </View>
      </View>
    </View>
  )
}