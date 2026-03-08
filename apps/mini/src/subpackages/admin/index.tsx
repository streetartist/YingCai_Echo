import { useState } from 'react'
import { View, Text, ScrollView, Image, Input } from '@tarojs/components'
import Taro from '@tarojs/taro'
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query'
import { userApi } from '../../services/user.service'
import { diaryApi } from '../../services/diary.service'
import { treeHoleApi } from '../../services/tree-hole.service'
import { discussionApi } from '../../services/discussion.service'
import { activityApi } from '../../services/activity.service'
import { useAuthStore } from '../../store/auth.store'
import './index.scss'

type Tab = 'users' | 'all_users' | 'diary' | 'treehole' | 'discussion' | 'activity'

const TABS: Array<{ key: Tab; label: string }> = [
  { key: 'users', label: '用户审核' },
  { key: 'all_users', label: '成员管理' },
  { key: 'diary', label: '日志审核' },
  { key: 'treehole', label: '树洞审核' },
  { key: 'discussion', label: '讨论审核' },
  { key: 'activity', label: '活动审核' },
]

export default function AdminPage() {
  const [tab, setTab] = useState<Tab>('users')

  return (
    <View className='admin-page'>
      <View className='admin-header'>
        <Text className='admin-title'>管理中心</Text>
      </View>

      <View className='admin-tabs-wrap'>
        <ScrollView scrollX className='admin-tabs' enhanced showScrollbar={false}>
          {TABS.map((t) => (
            <View
              key={t.key}
              className={`admin-tab ${tab === t.key ? 'admin-tab--active' : ''}`}
              onClick={() => setTab(t.key)}
            >
              <Text>{t.label}</Text>
            </View>
          ))}
        </ScrollView>
      </View>

      <ScrollView scrollY className='admin-scroll'>
        <View className='admin-list-container'>
          {tab === 'users' && <UserPendingList />}
          {tab === 'all_users' && <AllUsersList />}
          {tab === 'diary' && <DiaryPendingList />}
          {tab === 'treehole' && <TreeHolePendingList />}
          {tab === 'discussion' && <DiscussionPendingList />}
          {tab === 'activity' && <ActivityPendingList />}
        </View>
      </ScrollView>
    </View>
  )
}

// ─── 成员管理 ───────────────────────────────────────────────────

function AllUsersList() {
  const [keyword, setKeyword] = useState('')
  const queryClient = useQueryClient()
  const { role: myRole } = useAuthStore()
  const isSuperAdmin = myRole === 'SUPER_ADMIN'
  
  const { data, isLoading } = useQuery({
    queryKey: ['admin-all-users', keyword],
    queryFn: () => userApi.list({ keyword, pageSize: 100 }),
  })

  const setRoleMutation = useMutation({
    mutationFn: ({ id, role }: { id: number; role: string }) => userApi.setRole(id, role),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['admin-all-users'] })
      Taro.showToast({ title: '已更新角色', icon: 'success' })
    },
  })

  const banMutation = useMutation({
    mutationFn: (id: number) => userApi.ban(id),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['admin-all-users'] })
      Taro.showToast({ title: '已封禁', icon: 'success' })
    },
  })

  const unbanMutation = useMutation({
    mutationFn: (id: number) => userApi.unban(id),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['admin-all-users'] })
      Taro.showToast({ title: '已解封', icon: 'success' })
    },
  })

  const deleteMutation = useMutation({
    mutationFn: (id: number) => userApi.delete(id),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['admin-all-users'] })
      Taro.showToast({ title: '已永久移除', icon: 'success' })
    },
    onError: (e: any) => {
      Taro.showModal({ title: '操作失败', content: e.message || '权限不足', showCancel: false })
    },
  })

  const handleRoleChange = (id: number, currentRole: string) => {
    const roles = ['MEMBER', 'CLASS_OFFICER', 'ADMIN_L1', 'ADMIN_L2']
    const roleLabels = ['正式成员', '班委', '管理员', '高级管理员']
    
    Taro.showActionSheet({
      itemList: roleLabels,
      success: (res) => {
        const newRole = roles[res.tapIndex]
        if (newRole !== currentRole) {
          setRoleMutation.mutate({ id, role: newRole })
        }
      },
    })
  }

  const handleBanToggle = (u: any) => {
    Taro.showModal({
      title: u.isActive ? '确定封禁？' : '确定解封？',
      content: u.isActive ? '该用户将无法登录小程序' : '该用户将恢复使用权限',
      success: (res) => {
        if (res.confirm) {
          u.isActive ? banMutation.mutate(u.id) : unbanMutation.mutate(u.id)
        }
      },
    })
  }

  const handleDelete = (u: any) => {
    Taro.showModal({
      title: '确定删除成员？',
      content: `将永久移除成员 ${u.profile?.realName ?? u.nickname}，此操作不可撤销`,
      confirmText: '确定删除',
      confirmColor: '#FF3B30',
      success: (res) => {
        if (res.confirm) {
          deleteMutation.mutate(u.id)
        }
      },
    })
  }

  if (isLoading) return <PendingLoading />
  const items = (data as any)?.items ?? []

  return (
    <View>
      <View className='admin-search-wrap'>
        <View className='admin-search-bar'>
          <Input
            className='admin-search-input'
            placeholder='搜索成员姓名或昵称'
            onInput={(e) => setKeyword(e.detail.value)}
          />
        </View>
      </View>

      {items.map((u: any) => (
        <View key={u.id} className='admin-card'>
          <View className='admin-card-header'>
            {u.avatarUrl ? (
              <Image className='admin-card-avatar' src={u.avatarUrl} mode='aspectFill' />
            ) : (
              <View className='admin-card-avatar' style={{ background: '#4A72FF14', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                <Text style={{ fontSize: '20px', color: '#4A72FF', fontWeight: 700 }}>{u.nickname[0]}</Text>
              </View>
            )}
            <View className='admin-card-info'>
              <View style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                <Text className='admin-card-title' numberOfLines={1}>{u.profile?.realName ?? u.nickname}</Text>
                <Text className='admin-card-role'>{roleLabel(u.role)}</Text>
                {!u.isActive && <Text className='admin-card-status admin-card-status--banned'>已封禁</Text>}
              </View>
              <Text className='admin-card-sub'>ID: {u.id} · {u.nickname}</Text>
            </View>
          </View>
          <View className='admin-card-actions'>
            <View className='admin-btn admin-btn--role' onClick={() => handleRoleChange(u.id, u.role)}>
              <Text>角色</Text>
            </View>
            <View 
              className={`admin-btn ${u.isActive ? 'admin-btn--ban' : 'admin-btn--unban'}`} 
              onClick={() => handleBanToggle(u)}
            >
              <Text>{u.isActive ? '封禁' : '解封'}</Text>
            </View>
            {isSuperAdmin && (
              <View className='admin-btn admin-btn--delete' onClick={() => handleDelete(u)}>
                <Text>删除</Text>
              </View>
            )}
          </View>
        </View>
      ))}
      
      {items.length === 0 && <PendingEmpty />}
    </View>
  )
}

// ─── 各类审核列表 ───────────────────────────────────────────────

function UserPendingList() {
  const queryClient = useQueryClient()
  const { data, isLoading } = useQuery({
    queryKey: ['admin-users-pending'],
    queryFn: () => userApi.pendingUsers({ pageSize: 50 }),
  })

  const approveMutation = useMutation({
    mutationFn: (id: number) => userApi.approve(id),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['admin-users-pending'] })
      Taro.showToast({ title: '已通过', icon: 'success' })
    },
  })

  const rejectMutation = useMutation({
    mutationFn: (id: number) => userApi.reject(id),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['admin-users-pending'] })
      Taro.showToast({ title: '已拒绝', icon: 'success' })
    },
  })

  if (isLoading) return <PendingLoading />
  const items = (data as any)?.items ?? []

  return (
    <View>
      {items.map((u: any) => (
        <View key={u.id} className='admin-card'>
          <View className='admin-card-header'>
            <View className='admin-card-avatar' style={{ display: 'flex', alignItems: 'center', justifyContent: 'center', background: '#F2F4F7' }}>
              <Text style={{ fontSize: '32px' }}>👤</Text>
            </View>
            <View className='admin-card-info'>
              <Text className='admin-card-title'>{u.nickname}</Text>
              <Text className='admin-card-sub'>申请于 {new Date(u.createdAt).toLocaleDateString()}</Text>
            </View>
          </View>
          <View className='admin-card-actions'>
            <View className='admin-btn admin-btn--reject' onClick={() => rejectMutation.mutate(u.id)}>
              <Text>拒绝</Text>
            </View>
            <View className='admin-btn admin-btn--approve' onClick={() => approveMutation.mutate(u.id)}>
              <Text>批准加入</Text>
            </View>
          </View>
        </View>
      ))}
      {items.length === 0 && <PendingEmpty />}
    </View>
  )
}

function DiaryPendingList() {
  const queryClient = useQueryClient()
  const { data, isLoading } = useQuery({
    queryKey: ['admin-diary-pending'],
    queryFn: () => diaryApi.pendingDiaries({ pageSize: 50 }),
  })

  const approveMutation = useMutation({
    mutationFn: (id: number) => diaryApi.approve(id),
    onSuccess: () => queryClient.invalidateQueries({ queryKey: ['admin-diary-pending'] }),
  })
  const rejectMutation = useMutation({
    mutationFn: (id: number) => diaryApi.reject(id),
    onSuccess: () => queryClient.invalidateQueries({ queryKey: ['admin-diary-pending'] }),
  })

  if (isLoading) return <PendingLoading />
  const items = (data as any)?.items ?? []

  return (
    <View>
      {items.map((d: any) => (
        <View key={d.id} className='admin-card'>
          <View className='admin-card-header'>
            <View className='admin-card-avatar' style={{ display: 'flex', alignItems: 'center', justifyContent: 'center', background: '#F2F4F7' }}>
              <Text style={{ fontSize: '32px' }}>📖</Text>
            </View>
            <View className='admin-card-info'>
              <Text className='admin-card-title'>{d.title}</Text>
              <Text className='admin-card-sub'>由 {d.creator?.nickname ?? '未知'} 发起</Text>
            </View>
          </View>
          <View className='admin-card-actions'>
            <View className='admin-btn admin-btn--reject' onClick={() => rejectMutation.mutate(d.id)}>
              <Text>违规</Text>
            </View>
            <View className='admin-btn admin-btn--approve' onClick={() => approveMutation.mutate(d.id)}>
              <Text>通过审核</Text>
            </View>
          </View>
        </View>
      ))}
      {items.length === 0 && <PendingEmpty />}
    </View>
  )
}

function TreeHolePendingList() {
  const queryClient = useQueryClient()
  const { data, isLoading } = useQuery({
    queryKey: ['admin-treehole-pending'],
    queryFn: () => treeHoleApi.pending({ pageSize: 50 }),
  })

  const approveMutation = useMutation({
    mutationFn: (id: number) => treeHoleApi.approve(id),
    onSuccess: () => queryClient.invalidateQueries({ queryKey: ['admin-treehole-pending'] }),
  })
  const rejectMutation = useMutation({
    mutationFn: (id: number) => treeHoleApi.reject(id),
    onSuccess: () => queryClient.invalidateQueries({ queryKey: ['admin-treehole-pending'] }),
  })

  if (isLoading) return <PendingLoading />
  const items = (data as any)?.items ?? []

  return (
    <View>
      {items.map((p: any) => (
        <View key={p.id} className='admin-card'>
          <View className='admin-card-info'>
            <Text style={{ fontSize: '28px', color: '#3A3A3C', lineHeight: 1.6 }}>{p.content}</Text>
          </View>
          <View className='admin-card-actions'>
            <View className='admin-btn admin-btn--reject' onClick={() => rejectMutation.mutate(p.id)}>
              <Text>拒绝</Text>
            </View>
            <View className='admin-btn admin-btn--approve' onClick={() => approveMutation.mutate(p.id)}>
              <Text>通过</Text>
            </View>
          </View>
        </View>
      ))}
      {items.length === 0 && <PendingEmpty />}
    </View>
  )
}

function DiscussionPendingList() {
  const queryClient = useQueryClient()
  const { data, isLoading } = useQuery({
    queryKey: ['admin-discussion-pending'],
    queryFn: () => discussionApi.pending({ pageSize: 50 }),
  })

  const approveMutation = useMutation({
    mutationFn: (id: number) => discussionApi.approve(id),
    onSuccess: () => queryClient.invalidateQueries({ queryKey: ['admin-discussion-pending'] }),
  })
  const rejectMutation = useMutation({
    mutationFn: (id: number) => discussionApi.reject(id),
    onSuccess: () => queryClient.invalidateQueries({ queryKey: ['admin-discussion-pending'] }),
  })

  if (isLoading) return <PendingLoading />
  const items = (data as any)?.items ?? []

  return (
    <View>
      {items.map((d: any) => (
        <View key={d.id} className='admin-card'>
          <View className='admin-card-header'>
            <View className='admin-card-info'>
              <Text className='admin-card-title'>{d.title}</Text>
              <Text className='admin-card-sub'>by {d.author?.nickname ?? '—'}</Text>
            </View>
          </View>
          <View className='admin-card-actions'>
            <View className='admin-btn admin-btn--reject' onClick={() => rejectMutation.mutate(d.id)}>
              <Text>拒绝</Text>
            </View>
            <View className='admin-btn admin-btn--approve' onClick={() => approveMutation.mutate(d.id)}>
              <Text>通过</Text>
            </View>
          </View>
        </View>
      ))}
      {items.length === 0 && <PendingEmpty />}
    </View>
  )
}

function ActivityPendingList() {
  const queryClient = useQueryClient()
  const { data, isLoading } = useQuery({
    queryKey: ['admin-activity-pending'],
    queryFn: () => activityApi.pending({ pageSize: 50 }),
  })

  const approveMutation = useMutation({
    mutationFn: (id: number) => activityApi.approve(id),
    onSuccess: () => queryClient.invalidateQueries({ queryKey: ['admin-activity-pending'] }),
  })
  const rejectMutation = useMutation({
    mutationFn: (id: number) => activityApi.reject(id),
    onSuccess: () => queryClient.invalidateQueries({ queryKey: ['admin-activity-pending'] }),
  })

  if (isLoading) return <PendingLoading />
  const items = (data as any)?.items ?? []

  return (
    <View>
      {items.map((a: any) => (
        <View key={a.id} className='admin-card'>
          <View className='admin-card-header'>
            <View className='admin-card-info'>
              <Text className='admin-card-title'>{a.title}</Text>
              <Text className='admin-card-sub'>
                {a.type} · {a.organizer?.nickname ?? '—'}
              </Text>
            </View>
          </View>
          <View className='admin-card-actions'>
            <View className='admin-btn admin-btn--reject' onClick={() => rejectMutation.mutate(a.id)}>
              <Text>拒绝</Text>
            </View>
            <View className='admin-btn admin-btn--approve' onClick={() => approveMutation.mutate(a.id)}>
              <Text>通过</Text>
            </View>
          </View>
        </View>
      ))}
      {items.length === 0 && <PendingEmpty />}
    </View>
  )
}

// ─── 辅助 ─────────────────────────────────────────────────────

function PendingLoading() {
  return <View className='admin-state'><Text>正在加载列表...</Text></View>
}

function PendingEmpty() {
  return <View className='admin-state'><Text>一切都井然有序{"\n"}暂无待处理项 ✓</Text></View>
}

function roleLabel(role: string) {
  const map: Record<string, string> = {
    MEMBER: '成员',
    CLASS_OFFICER: '班委',
    ADMIN_L1: '管理员',
    ADMIN_L2: '高级管理员',
    SUPER_ADMIN: '超级管理员',
  }
  return map[role] ?? role
}