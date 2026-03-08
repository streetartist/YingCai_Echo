module.exports = {
  presets: [
    [
      'taro',
      {
        framework: 'react',
        ts: true,
        targets: {
          ios: '9',
          android: '5',
        },
      },
    ],
  ],
  plugins: [
    ['@babel/plugin-transform-class-properties', { loose: true }],
    ['@babel/plugin-transform-private-methods', { loose: true }],
    ['@babel/plugin-transform-private-property-in-object', { loose: true }],
  ],
}
