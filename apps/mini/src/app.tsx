import { useEffect } from 'react'
import { QueryClient, QueryClientProvider } from '@tanstack/react-query'
import Taro from '@tarojs/taro'
import { useAuthStore } from './store/auth.store'

const queryClient = new QueryClient({
  defaultOptions: {
    queries: {
      retry: 1,
      staleTime: 1000 * 60 * 5, // 5 分钟
    },
  },
})

function App({ children }: { children: React.ReactNode }) {
  const { loadTokens } = useAuthStore()

  useEffect(() => {
    // 启动时从本地存储恢复 token
    loadTokens()
  }, [loadTokens])

  return (
    <QueryClientProvider client={queryClient}>
      {children}
    </QueryClientProvider>
  )
}

export default App
