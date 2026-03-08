import { useState } from 'react'
import { View, Text, Input, Textarea, ScrollView, Picker } from '@tarojs/components'
import Taro from '@tarojs/taro'
import { useMutation, useQueryClient } from '@tanstack/react-query'
import { activityApi } from '../../services/activity.service'
import './create.scss'

const TYPES = [
  { value: 'MEAL', label: '🍜 约饭' },
  { value: 'SPORT', label: '⛹️ 运动' },
  { value: 'RUNNING', label: '🏃 跑步' },
  { value: 'STUDY', label: '📚 学习' },
  { value: 'OTHER', label: '🎉 其他' },
]

export default function CreateActivityPage() {
  const queryClient = useQueryClient()
  const [title, setTitle] = useState('')
  const [description, setDescription] = useState('')
  const [typeIndex, setTypeIndex] = useState(0)
  const [location, setLocation] = useState('')
  const [startDate, setStartDate] = useState('')
  const [startTime, setStartTime] = useState('')
  const [maxCount, setMaxCount] = useState('')

  const createMutation = useMutation({
    mutationFn: () => {
      const startTimeStr = startDate && startTime ? `${startDate}T${startTime}:00` : ''
      return activityApi.create({
        title: title.trim(),
        description: description.trim(),
        type: TYPES[typeIndex].value,
        location: location.trim() || undefined,
        startTime: startTimeStr,
        maxParticipants: maxCount ? Number(maxCount) : undefined,
      })
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['activities'] })
      Taro.showToast({ title: '已提交，等待审核', icon: 'success' })
      setTimeout(() => Taro.navigateBack(), 1500)
    },
    onError: (e: Error) => {
      Taro.showToast({ title: e.message, icon: 'error' })
    },
  })

  const handleSubmit = () => {
    if (!title.trim()) {
      Taro.showToast({ title: '请填写活动名称', icon: 'error' }); return
    }
    if (!description.trim()) {
      Taro.showToast({ title: '请填写活动描述', icon: 'error' }); return
    }
    if (!startDate || !startTime) {
      Taro.showToast({ title: '请选择活动时间', icon: 'error' }); return
    }
    createMutation.mutate()
  }

  return (
    <View className='create-act-page'>
      <ScrollView scrollY className='create-act-scroll'>
        <View className='create-act-form'>

          <View className='form-item'>
            <Text className='form-label'>活动名称 *</Text>
            <Input
              className='form-input'
              value={title}
              onInput={(e) => setTitle(e.detail.value)}
              placeholder='输入活动名称'
              maxlength={50}
            />
          </View>

          <View className='form-item'>
            <Text className='form-label'>活动类型 *</Text>
            <Picker
              mode='selector'
              range={TYPES.map((t) => t.label)}
              value={typeIndex}
              onChange={(e) => setTypeIndex(Number(e.detail.value))}
            >
              <View className='form-picker'>
                <Text>{TYPES[typeIndex].label}</Text>
                <Text className='picker-arrow'>›</Text>
              </View>
            </Picker>
          </View>

          <View className='form-item'>
            <Text className='form-label'>活动详情 *</Text>
            <Textarea
              className='form-textarea'
              value={description}
              onInput={(e) => setDescription(e.detail.value)}
              placeholder='介绍一下活动内容...'
              maxlength={2000}
              autoHeight
            />
          </View>

          <View className='form-item'>
            <Text className='form-label'>活动地点</Text>
            <Input
              className='form-input'
              value={location}
              onInput={(e) => setLocation(e.detail.value)}
              placeholder='填写地点（可选）'
              maxlength={50}
            />
          </View>

          <View className='form-row'>
            <View className='form-item form-item--half'>
              <Text className='form-label'>活动日期 *</Text>
              <Picker
                mode='date'
                value={startDate}
                onChange={(e) => setStartDate(String(e.detail.value))}
              >
                <View className='form-picker'>
                  <Text>{startDate || '选择日期'}</Text>
                  <Text className='picker-arrow'>›</Text>
                </View>
              </Picker>
            </View>
            <View className='form-item form-item--half'>
              <Text className='form-label'>活动时间 *</Text>
              <Picker
                mode='time'
                value={startTime}
                onChange={(e) => setStartTime(String(e.detail.value))}
              >
                <View className='form-picker'>
                  <Text>{startTime || '选择时间'}</Text>
                  <Text className='picker-arrow'>›</Text>
                </View>
              </Picker>
            </View>
          </View>

          <View className='form-item'>
            <Text className='form-label'>最大人数（不填为不限）</Text>
            <Input
              className='form-input'
              value={maxCount}
              onInput={(e) => setMaxCount(e.detail.value)}
              placeholder='留空则不限人数'
              type='number'
            />
          </View>
        </View>

        <View style={{ height: '160px' }} />
      </ScrollView>

      <View className='create-act-footer'>
        <View className='create-act-submit' onClick={handleSubmit}>
          <Text>{createMutation.isLoading ? '提交中...' : '发起活动'}</Text>
        </View>
      </View>
    </View>
  )
}
