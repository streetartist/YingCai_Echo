import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/models/content.dart';
import '../../../core/network/api_service.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../shared/providers/diary_provider.dart';
import '../../../shared/widgets/user_avatar.dart';
import '../../../shared/widgets/empty_state.dart';

class DiaryListScreen extends ConsumerWidget {
  const DiaryListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          _DiaryAppBar(),
          const SliverPadding(
            padding: EdgeInsets.fromLTRB(20, 4, 20, 0),
            sliver: _DiaryGrid(),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/diary/create'),
        icon: const Icon(Icons.add_rounded, size: 24),
        label: const Text('发起日志'),
        backgroundColor: AppColors.diary,
        foregroundColor: Colors.white,
        elevation: 4,
      ),
    );
  }
}

class _DiaryAppBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 160,
      pinned: true,
      backgroundColor: AppColors.diary,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF4FC3F7), Color(0xFF039BE5)],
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
                    '📖 班级日志',
                    style: AppTextStyles.headlineLarge.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 30,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '共同书写班级故事，楼层接力续写',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: Colors.white.withOpacity(0.9),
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

class _DiaryGrid extends ConsumerWidget {
  const _DiaryGrid();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final diariesAsync = ref.watch(diariesProvider(1));

    if (diariesAsync.isLoading) {
      return const SliverFillRemaining(
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (diariesAsync.hasError) {
      return SliverFillRemaining(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 40, color: AppColors.error),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => ref.invalidate(diariesProvider(1)),
                child: const Text('重试'),
              ),
            ],
          ),
        ),
      );
    }

    final diaries = diariesAsync.valueOrNull?.items ?? [];

    if (diaries.isEmpty) {
      return const SliverFillRemaining(
        child: EmptyState(
          icon: Icons.auto_stories_outlined,
          title: '暂无日志',
          description: '快来发起第一个班级日志吧',
        ),
      );
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) => _DiaryCard(diary: diaries[index])
            .animate()
            .fadeIn(delay: Duration(milliseconds: 60 * index))
            .slideY(begin: 0.1, delay: Duration(milliseconds: 60 * index), curve: Curves.easeOutQuad),
        childCount: diaries.length,
      ),
    );
  }
}

class _DiaryCard extends ConsumerWidget {
  const _DiaryCard({required this.diary});
  final ClassDiary diary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider);
    final isOwner = currentUser != null && diary.author.id == currentUser.id;

    return GestureDetector(
      onTap: () => context.push('/diary/${diary.id}'),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: AppColors.shadowCard,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header indicator
              Container(
                height: 5,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.diary,
                      AppColors.diary.withOpacity(0.3),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            diary.title,
                            style: AppTextStyles.headlineSmall.copyWith(
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (diary.status == DiaryStatus.closed)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceVariant,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.lock_rounded, size: 12, color: AppColors.textSecondary),
                                const SizedBox(width: 4),
                                Text(
                                  '已封楼',
                                  style: AppTextStyles.labelSmall.copyWith(
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (isOwner) ...[
                          const SizedBox(width: 4),
                          GestureDetector(
                            onTap: () => _showDeleteDialog(context, ref),
                            child: const Icon(Icons.delete_outline_rounded,
                                size: 18, color: AppColors.textTertiary),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      diary.description ?? '记录我们共同的记忆…',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 16),
                    // Stats row
                    Row(
                      children: [
                        _StatBadge(
                          icon: Icons.layers_rounded,
                          value: '${diary.floorCount} 楼层',
                          color: AppColors.diary,
                        ),
                        const SizedBox(width: 14),
                        _StatBadge(
                          icon: Icons.people_alt_rounded,
                          value: '${diary.participantCount} 人参与',
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 14),
                        _StatBadge(
                          icon: Icons.visibility_rounded,
                          value: '${diary.viewCount}',
                          color: AppColors.textTertiary,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Divider(height: 1, color: AppColors.outlineVariant),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        UserAvatar(
                          name: diary.author.nickname,
                          avatarUrl: diary.author.avatarUrl,
                          size: 32,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                diary.author.nickname,
                                style: AppTextStyles.labelMedium.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '发起于 ${DateFormat('yyyy-MM-dd').format(diary.createdAt)}',
                                style: AppTextStyles.caption,
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.diary.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            _formatUpdateTime(diary.updatedAt),
                            style: AppTextStyles.labelSmall.copyWith(
                              color: AppColors.diary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('删除日志'),
        content: const Text('确认删除这条日志？所有楼层内容将一并删除。'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await ref.read(apiServiceProvider).deleteDiary(diary.id);
                ref.invalidate(diariesProvider(1));
                if (context.mounted) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(const SnackBar(content: Text('已删除')));
                }
              } catch (_) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(const SnackBar(content: Text('删除失败，请稍后再试')));
                }
              }
            },
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }

  String _formatUpdateTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}分钟前更新';
    if (diff.inHours < 24) return '${diff.inHours}小时前更新';
    if (diff.inDays < 7) return '${diff.inDays}天前更新';
    return DateFormat('MM-dd').format(dt) + '更新';
  }
}

class _StatBadge extends StatelessWidget {
  const _StatBadge({
    required this.icon,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(
            value,
            style: AppTextStyles.labelSmall.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
