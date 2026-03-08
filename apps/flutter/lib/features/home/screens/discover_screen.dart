import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/providers/diary_provider.dart';
import '../../../shared/providers/activity_provider.dart';
import '../../../shared/widgets/gradient_card.dart';
import '../../../shared/widgets/section_header.dart';

class DiscoverPage extends ConsumerWidget {
  const DiscoverPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          const _DiscoverAppBar(),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const _FeatureGrid(),
                const SizedBox(height: 28),
                const _TrendingSection(),
                const SizedBox(height: 80),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _DiscoverAppBar extends StatelessWidget {
  const _DiscoverAppBar();

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 150,
      pinned: true,
      backgroundColor: AppColors.primary,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.primary, Color(0xFF3949AB)],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 36),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    '✨ 发现',
                    style: AppTextStyles.headlineLarge.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.2,
                      fontSize: 30,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '探索更多精彩班级内容',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: Colors.white.withOpacity(0.85),
                      letterSpacing: 0.5,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        collapseMode: CollapseMode.parallax,
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(20),
        child: Container(
          height: 20,
          decoration: const BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
        ),
      ),
    );
  }
}

class _FeatureGrid extends StatelessWidget {
  const _FeatureGrid();

  static const _features = [
    (
      icon: '🎂',
      title: '生日墙',
      desc: '记住每个日子',
      gradient: AppColors.gradientBirthday,
      route: '/birthday',
    ),
    (
      icon: '🌳',
      title: '树洞',
      desc: '倾听你的心声',
      gradient: AppColors.gradientTreeHole,
      route: '/tree-hole',
    ),
    (
      icon: '🏃',
      title: '活动广场',
      desc: '一起来运动吧',
      gradient: AppColors.gradientWarm,
      route: '/activity',
    ),
    (
      icon: '💬',
      title: '讨论区',
      desc: '分享、交流、提问',
      gradient: AppColors.gradientMint,
      route: '/discussion',
    ),
    (
      icon: '🏫',
      title: '班级文化',
      desc: '我们的共同故事',
      gradient: LinearGradient(
        colors: [Color(0xFFFFA726), Color(0xFFFF7043)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      route: '/culture',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: '功能导航',
          padding: EdgeInsets.fromLTRB(0, 0, 0, 8),
        ),
        GridView.builder(
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            childAspectRatio: 1.6,
          ),
          itemCount: _features.length,
          itemBuilder: (context, i) {
            final f = _features[i];
            return GestureDetector(
              onTap: () => context.push(f.route),
              child: GradientCard(
                gradient: f.gradient,
                borderRadius: 20,
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(f.icon, style: const TextStyle(fontSize: 24)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            f.title,
                            style: AppTextStyles.titleMedium.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            f.desc,
                            style: AppTextStyles.caption.copyWith(
                              color: Colors.white.withOpacity(0.85),
                              fontSize: 10,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            )
                .animate()
                .fadeIn(delay: Duration(milliseconds: 60 * i))
                .scale(delay: Duration(milliseconds: 60 * i), curve: Curves.easeOutBack);
          },
        ),
      ],
    );
  }
}

class _TrendingSection extends ConsumerWidget {
  const _TrendingSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final diariesAsync = ref.watch(diariesProvider(1));
    final activitiesAsync = ref.watch(activitiesProvider((1, null, 'OPEN')));
    final diaries = diariesAsync.valueOrNull?.items ?? [];
    final activities = activitiesAsync.valueOrNull?.items ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: '热门推荐',
          padding: EdgeInsets.fromLTRB(0, 12, 0, 10),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            boxShadow: AppColors.shadowCard,
          ),
          child: Column(
            children: [
              if (diaries.isNotEmpty)
                _TrendingItem(
                  emoji: '🔥',
                  title: '热门日志：${diaries[0].title}',
                  category: '班级日志',
                  onTap: () => context.push('/diary/${diaries[0].id}'),
                ),
              const Divider(height: 1, indent: 64),
              if (activities.isNotEmpty)
                _TrendingItem(
                  emoji: '🏀',
                  title: '热门活动：${activities[0].title}',
                  category: '活动广场',
                  onTap: () => context.push('/activity/${activities[0].id}'),
                ),
              const Divider(height: 1, indent: 64),
              _TrendingItem(
                emoji: '🎵',
                title: '今日推荐：感受音乐的力量',
                category: '今日推荐',
                onTap: () => context.push('/home'),
              ),
              const Divider(height: 1, indent: 64),
              _TrendingItem(
                emoji: '🌳',
                title: '树洞：匿名分享你的心事',
                category: '树洞',
                onTap: () => context.push('/tree-hole'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TrendingItem extends StatelessWidget {
  const _TrendingItem({
    required this.emoji,
    required this.title,
    required this.category,
    required this.onTap,
  });

  final String emoji;
  final String title;
  final String category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.center,
        child: Text(emoji, style: const TextStyle(fontSize: 22)),
      ),
      title: Text(
        title,
        style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(category, style: AppTextStyles.caption),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        size: 20,
        color: AppColors.textTertiary,
      ),
      onTap: onTap,
    );
  }
}
