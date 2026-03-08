import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/network/api_service.dart';
import '../../../shared/models/content.dart';
import '../../../shared/models/user.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../shared/providers/announcement_provider.dart';
import '../../../shared/providers/activity_provider.dart';
import '../../../shared/widgets/gradient_card.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/user_avatar.dart';
import '../../birthday/providers/birthday_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(announcementsProvider);
          ref.invalidate(todayRecommendationsProvider);
          ref.invalidate(upcomingActivitiesProvider);
          ref.invalidate(todayBirthdaysProvider);
        },
        child: CustomScrollView(
          slivers: [
            _HomeAppBar(user: user),
            const SliverPadding(
              padding: EdgeInsets.only(top: 8),
              sliver: SliverToBoxAdapter(child: _TodayBirthdayBanner()),
            ),
            const SliverPadding(
              padding: EdgeInsets.only(top: 12),
              sliver: SliverToBoxAdapter(child: _AnnouncementSection()),
            ),
            const SliverPadding(
              padding: EdgeInsets.only(top: 12),
              sliver: SliverToBoxAdapter(child: _QuickNavSection()),
            ),
            const SliverPadding(
              padding: EdgeInsets.only(top: 12),
              sliver: SliverToBoxAdapter(child: _DailyRecommendSection()),
            ),
            const SliverPadding(
              padding: EdgeInsets.only(top: 12),
              sliver: SliverToBoxAdapter(child: _UpcomingActivitiesSection()),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }
}

class _HomeAppBar extends StatelessWidget {
  const _HomeAppBar({required this.user});
  final dynamic user;

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 170,
      floating: false,
      pinned: true,
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.parallax,
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.primary, Color(0xFF5C6BC0)],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 2, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _greeting(),
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: Colors.white.withOpacity(0.8),
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              user?.nickname ?? '同学',
                              style: AppTextStyles.headlineMedium.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 22,
                              ),
                            ),
                          ],
                        ),
                      ),
                      UserAvatar(
                        name: user?.nickname ?? '?',
                        avatarUrl: user?.avatarUrl,
                        size: 44,
                        showBorder: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _SearchBar(),
                ],
              ),
            ),
          ),
        ),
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

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 6) return '夜深了，注意休息';
    if (hour < 11) return '早上好！新的一天开始了';
    if (hour < 14) return '中午好！记得吃饭';
    if (hour < 18) return '下午好！充满活力';
    if (hour < 22) return '晚上好！今天辛苦了';
    return '夜深了，注意休息';
  }
}

class _SearchBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          const SizedBox(width: 14),
          Icon(Icons.search_rounded, color: Colors.white.withOpacity(0.8), size: 20),
          const SizedBox(width: 10),
          Text(
            '搜索公告、日志、活动…',
            style: AppTextStyles.bodyMedium.copyWith(
              color: Colors.white.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Today Birthday Banner ────────────────────────────────────────────────────

class _TodayBirthdayBanner extends ConsumerWidget {
  const _TodayBirthdayBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final birthdayAsync = ref.watch(todayBirthdaysProvider);

    return birthdayAsync.when(
      data: (birthdays) {
        final today = birthdays.where((b) => b.isToday).toList();
        if (today.isEmpty) return const SizedBox.shrink();
        final names = today.map((b) => b.user.nickname).join('、');
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
          child: GradientCard(
            gradient: AppColors.gradientBirthday,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            borderRadius: 16,
            child: Row(
              children: [
                const Text('🎂', style: TextStyle(fontSize: 28)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '今日生日',
                        style: AppTextStyles.labelMedium.copyWith(
                          color: Colors.white.withOpacity(0.85),
                        ),
                      ),
                      Text(
                        '$names 生日快乐！',
                        style: AppTextStyles.titleMedium.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => context.push('/birthday'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.25),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '去祝福',
                      style: AppTextStyles.labelMedium.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1, curve: Curves.easeOutQuad);
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}

// ── Quick Navigation ─────────────────────────────────────────────────────────

class _QuickNavSection extends StatelessWidget {
  const _QuickNavSection();

  static const _navItems = [
    (icon: Icons.cake_rounded, label: '生日墙', color: AppColors.birthday, route: '/birthday'),
    (icon: Icons.auto_stories_rounded, label: '班级日志', color: AppColors.diary, route: '/diary'),
    (icon: Icons.chat_bubble_rounded, label: '树洞', color: AppColors.treeHole, route: '/tree-hole'),
    (icon: Icons.sports_basketball_rounded, label: '活动', color: AppColors.activity, route: '/activity'),
    (icon: Icons.forum_rounded, label: '讨论区', color: AppColors.discussion, route: '/discussion'),
    (icon: Icons.school_rounded, label: '班级文化', color: AppColors.culture, route: '/culture'),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SectionHeader(title: '功能入口', padding: EdgeInsets.fromLTRB(20, 12, 20, 8)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: GridView.count(
            crossAxisCount: 3,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.1,
            children: _navItems.asMap().entries.map((entry) {
              final (i, item) = (entry.key, entry.value);
              return _QuickNavItem(
                icon: item.icon,
                label: item.label,
                color: item.color,
                onTap: () => context.push(item.route),
              )
                  .animate()
                  .fadeIn(delay: Duration(milliseconds: 50 * i))
                  .scale(delay: Duration(milliseconds: 50 * i), curve: Curves.easeOutBack);
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _QuickNavItem extends StatelessWidget {
  const _QuickNavItem({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color, size: 26),
              ),
              const SizedBox(height: 10),
              Text(
                label,
                style: AppTextStyles.labelMedium.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Announcement Section ─────────────────────────────────────────────────────

class _AnnouncementSection extends ConsumerWidget {
  const _AnnouncementSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final announcementsAsync = ref.watch(announcementsProvider);
    final userRole = ref.watch(currentRoleProvider);
    final canPost = userRole.canPublishDirect;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
          child: Row(
            children: [
              Expanded(
                child: SectionHeader(
                  title: '班级公告',
                  padding: EdgeInsets.zero,
                  accentColor: AppColors.secondary,
                ),
              ),
              if (canPost)
                GestureDetector(
                  onTap: () => _showCreateAnnouncementSheet(context, ref),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.secondary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.add_rounded, size: 14, color: AppColors.secondary),
                        const SizedBox(width: 4),
                        Text(
                          '发公告',
                          style: AppTextStyles.labelMedium.copyWith(
                            color: AppColors.secondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        SizedBox(
          height: 140,
          child: announcementsAsync.when(
            data: (announcements) {
              if (announcements.isEmpty) {
                return const Center(
                  child: Text('暂无公告', style: TextStyle(color: AppColors.textTertiary)),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                itemCount: announcements.length,
                separatorBuilder: (_, __) => const SizedBox(width: 14),
                itemBuilder: (context, i) => _AnnouncementCard(announcement: announcements[i])
                    .animate()
                    .fadeIn(delay: Duration(milliseconds: 100 * i))
                    .slideX(begin: 0.1, delay: Duration(milliseconds: 100 * i)),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, __) => const Center(child: Text('加载失败', style: TextStyle(color: AppColors.textTertiary))),
          ),
        ),
      ],
    );
  }

  void _showCreateAnnouncementSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CreateAnnouncementSheet(parentRef: ref),
    );
  }
}

class _CreateAnnouncementSheet extends ConsumerStatefulWidget {
  const _CreateAnnouncementSheet({required this.parentRef});
  final WidgetRef parentRef;

  @override
  ConsumerState<_CreateAnnouncementSheet> createState() => _CreateAnnouncementSheetState();
}

class _CreateAnnouncementSheetState extends ConsumerState<_CreateAnnouncementSheet> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  bool _isPinned = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();
    if (title.isEmpty || content.isEmpty) return;

    setState(() => _isSubmitting = true);
    try {
      await ref.read(apiServiceProvider).createAnnouncement(
            title,
            content,
            isPinned: _isPinned,
          );
      widget.parentRef.invalidate(announcementsProvider);
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('发布失败，请重试')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.outline,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text('发布公告', style: AppTextStyles.headlineSmall),
          const SizedBox(height: 16),
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(
              hintText: '公告标题',
              labelText: '标题',
            ),
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _contentController,
            decoration: const InputDecoration(
              hintText: '公告内容…',
              labelText: '内容',
              alignLabelWithHint: true,
            ),
            maxLines: 3,
            textInputAction: TextInputAction.done,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text('置顶', style: AppTextStyles.bodyMedium),
              const Spacer(),
              Switch(
                value: _isPinned,
                onChanged: (v) => setState(() => _isPinned = v),
                activeColor: AppColors.secondary,
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isSubmitting ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.secondary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: _isSubmitting
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('发布'),
            ),
          ),
        ],
      ),
    );
  }
}

class _AnnouncementCard extends StatelessWidget {
  const _AnnouncementCard({required this.announcement});
  final Announcement announcement;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 280,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: AppColors.shadowCard,
        border: announcement.isPinned
            ? Border.all(color: AppColors.secondary.withOpacity(0.2), width: 1.5)
            : null,
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (announcement.isPinned)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '置顶',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.secondary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              Expanded(
                child: Text(
                  announcement.title,
                  style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Text(
              announcement.content,
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(_formatTime(announcement.createdAt), style: AppTextStyles.caption),
              const Icon(Icons.arrow_forward_rounded, size: 14, color: AppColors.textTertiary),
            ],
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}分钟前';
    if (diff.inHours < 24) return '${diff.inHours}小时前';
    return DateFormat('MM-dd').format(dt);
  }
}

// ── Daily Recommendation Section ─────────────────────────────────────────────

class _DailyRecommendSection extends ConsumerWidget {
  const _DailyRecommendSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recommAsync = ref.watch(todayRecommendationsProvider);

    return recommAsync.when(
      data: (recommends) {
        if (recommends.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(
              title: '今日推荐',
              padding: EdgeInsets.fromLTRB(20, 12, 20, 16),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: recommends.map((r) {
                  final (icon, gradient) = _getStyle(r.type);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _RecommendCard(
                      type: r.title,
                      icon: icon,
                      content: r.content,
                      gradient: gradient,
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  (String, Gradient) _getStyle(RecommendationType type) => switch (type) {
    RecommendationType.problem => ('🧮', AppColors.gradientPrimary),
    RecommendationType.song => ('🎵', AppColors.gradientBirthday),
    RecommendationType.quote => ('✨', AppColors.gradientMint),
  };
}

class _RecommendCard extends StatelessWidget {
  const _RecommendCard({
    required this.type,
    required this.icon,
    required this.content,
    required this.gradient,
  });

  final String type;
  final String icon;
  final String content;
  final Gradient gradient;

  @override
  Widget build(BuildContext context) {
    return GradientCard(
      gradient: gradient,
      borderRadius: 18,
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 36)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  type,
                  style: AppTextStyles.labelMedium.copyWith(
                    color: Colors.white.withOpacity(0.9),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  content,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: Colors.white,
                    height: 1.4,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Upcoming Activities ──────────────────────────────────────────────────────

class _UpcomingActivitiesSection extends ConsumerWidget {
  const _UpcomingActivitiesSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activitiesAsync = ref.watch(upcomingActivitiesProvider);

    return activitiesAsync.when(
      data: (activities) {
        if (activities.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: '近期活动',
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
              accentColor: AppColors.activity,
              action: () => context.push('/activity'),
              actionLabel: '查看全部',
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: activities.map((activity) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _ActivityPreviewCard(activity: activity),
                )).toList(),
              ),
            ),
          ],
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}

class _ActivityPreviewCard extends StatelessWidget {
  const _ActivityPreviewCard({required this.activity});
  final Activity activity;

  @override
  Widget build(BuildContext context) {
    final (emoji, color) = _getActivityStyle(activity.type);
    final max = activity.maxParticipants;
    final current = activity.currentParticipants;
    final progress = max > 0 ? current / max : 0.0;

    return GestureDetector(
      onTap: () => context.push('/activity/${activity.id}'),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppColors.shadowCard,
        ),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(child: Text(emoji, style: const TextStyle(fontSize: 28))),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(activity.title, style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(
                    _formatTime(activity.activityTime),
                    style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                  ),
                  if (max > 0) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: progress,
                              backgroundColor: color.withOpacity(0.1),
                              valueColor: AlwaysStoppedAnimation(color),
                              minHeight: 5,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          '$current/$max人',
                          style: AppTextStyles.caption.copyWith(color: color, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  (String, Color) _getActivityStyle(ActivityType type) => switch (type) {
    ActivityType.meal => ('🍜', AppColors.secondary),
    ActivityType.sport => ('🏀', AppColors.diary),
    ActivityType.running => ('🏃', AppColors.tertiary),
    ActivityType.study => ('📚', AppColors.primary),
    ActivityType.other => ('🎯', AppColors.activity),
  };

  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    if (dt.day == now.day) return '今天 ${DateFormat('HH:mm').format(dt)}';
    if (dt.day == now.day + 1) return '明天 ${DateFormat('HH:mm').format(dt)}';
    return DateFormat('MM-dd HH:mm').format(dt);
  }
}
