export default defineAppConfig({
  pages: [
    'pages/home/index',
    'pages/login/index',
    'pages/me/index',
  ],
  subPackages: [
    {
      root: 'subpackages/content',
      pages: [
        'diary/index',
        'diary/detail',
        'diary/create',
        'tree-hole/index',
        'discussion/index',
      ],
    },
    {
      root: 'subpackages/birthday',
      pages: ['index'],
    },
    {
      root: 'subpackages/activity',
      pages: ['index', 'detail', 'create'],
    },
    {
      root: 'subpackages/profile',
      pages: ['index'],
    },
    {
      root: 'subpackages/culture',
      pages: ['index'],
    },
    {
      root: 'subpackages/admin',
      pages: ['index'],
    },
  ],
  window: {
    backgroundTextStyle: 'light',
    navigationBarBackgroundColor: '#ffffff',
    navigationBarTitleText: '英才回响',
    navigationBarTextStyle: 'black',
  },
  tabBar: {
    color: '#999999',
    selectedColor: '#4F7BFF',
    backgroundColor: '#ffffff',
    borderStyle: 'white',
    list: [
      {
        pagePath: 'pages/home/index',
        text: '首页',
      },
      {
        pagePath: 'pages/me/index',
        text: '我的',
      },
    ],
  },
})
