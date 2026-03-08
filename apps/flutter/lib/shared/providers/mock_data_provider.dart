import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../models/content.dart';
import '../models/user.dart';

part 'mock_data_provider.g.dart';

@riverpod
User mockUser(Ref ref, int id) {
  return User(
    id: id,
    nickname: ['小明', '小红', '阿强', '美美', '大壮', '静静', '小刚', '芳芳'][id % 8],
    avatarUrl: 'https://api.dicebear.com/7.x/avataaars/svg?seed=$id',
    role: UserRole.member,
    approvalStatus: ApprovalStatus.approved,
    isActive: true,
    createdAt: DateTime.now().subtract(const Duration(days: 30)),
  );
}

@riverpod
List<Announcement> mockAnnouncements(Ref ref) {
  final author = ref.watch(mockUserProvider(1));
  return [
    Announcement(
      id: 1,
      title: '关于本学期期末考试安排的通知',
      content: '各位同学，本学期期末考试定于12月20日至25日进行，请做好复习准备。具体科目时间表已上传至附件，请大家及时查阅并合理安排复习进度。祝大家都能取得好成绩！',
      isPinned: true,
      author: author,
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    Announcement(
      id: 2,
      title: '班级聚餐活动通知',
      content: '本周五晚上6点，我们将在校门口的川菜馆举行本月班级聚餐，庆祝大家顺利完成期中项目。请报名的同学准时参加，如有特殊情况请提前告知班长。',
      isPinned: false,
      author: author,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    Announcement(
      id: 3,
      title: '图书馆志愿者招募',
      content: '校图书馆现招募一批长期志愿者，主要负责图书整理和阅读引导工作。感兴趣的同学请在下周一前到图书馆二楼办公室报名。',
      isPinned: false,
      author: author,
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
    ),
  ];
}

@riverpod
List<DailyRecommendation> mockRecommendations(Ref ref) {
  return [
    DailyRecommendation(
      id: 1,
      date: DateTime.now(),
      type: RecommendationType.problem,
      title: '今日一题',
      content: '设 f(x) 在 [0,1] 上连续，证明：∫₀¹ f(x)dx 存在。这是一道考研数学中非常基础但重要的定理证明。',
    ),
    DailyRecommendation(
      id: 2,
      date: DateTime.now(),
      type: RecommendationType.song,
      title: '每日一歌',
      content: '《少年》— 梦然\n"我还是从前那个少年，没有一丝丝改变，时间只不过是考验，种在心中信念丝毫未减…"',
    ),
    DailyRecommendation(
      id: 3,
      date: DateTime.now(),
      type: RecommendationType.quote,
      title: '每日鸡汤',
      content: '成功不是将来才有的，而是从决定去做的那一刻起，持续累积而成。每一天的努力都是为了遇见更好的自己。',
    ),
  ];
}

@riverpod
List<Activity> mockActivities(Ref ref) {
  return [
    Activity(
      id: 1,
      title: '周五约饭 | 食堂二楼',
      description: '好久没聚了，周五中午一起吃个饭吧！',
      type: ActivityType.meal,
      status: ActivityStatus.open,
      organizer: ref.watch(mockUserProvider(2)),
      activityTime: DateTime.now().add(const Duration(days: 2, hours: 4)),
      location: '食堂二楼川菜窗口',
      maxParticipants: 8,
      currentParticipants: 5,
      isJoined: false,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    Activity(
      id: 2,
      title: '下午打篮球 | 操场',
      description: '缺两个后卫，有时间的兄弟直接来。',
      type: ActivityType.sport,
      status: ActivityStatus.open,
      organizer: ref.watch(mockUserProvider(3)),
      activityTime: DateTime.now().add(const Duration(hours: 5)),
      location: '西操场3号篮框',
      maxParticipants: 10,
      currentParticipants: 8,
      isJoined: true,
      createdAt: DateTime.now().subtract(const Duration(hours: 10)),
    ),
  ];
}

@riverpod
List<ClassDiary> mockDiaries(Ref ref) {
  return List.generate(
    6,
    (i) => ClassDiary(
      id: i + 1,
      title: ['秋游记', '毕业季', '宿舍日常', '课堂趣事', '运动会', '元旦晚会'][i],
      description: '记录我们共同的记忆，那些闪光的日子…',
      author: ref.watch(mockUserProvider(i + 4)),
      status: i == 1 ? DiaryStatus.closed : DiaryStatus.open,
      contentStatus: ContentStatus.published,
      floorCount: (i + 1) * 3 + i,
      participantCount: i + 2,
      viewCount: (i + 1) * 120,
      createdAt: DateTime.now().subtract(Duration(days: i * 3 + 5)),
      updatedAt: DateTime.now().subtract(Duration(hours: i * 7 + 2)),
    ),
  );
}
