import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/models/user.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../shared/providers/user_stats_provider.dart';
import '../../../shared/widgets/gradient_card.dart';
import '../../../shared/widgets/tag_chip.dart';
import '../../../shared/widgets/user_avatar.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final role = ref.watch(currentRoleProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          _ProfileAppBar(user: user, role: role),
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                if (user?.profile?.bio != null) ...[
                  _BioSection(bio: user!.profile!.bio!),
                  const SizedBox(height: 16),
                ],
                if ((user?.profile?.tags ?? []).isNotEmpty) ...[
                  _TagsSection(tags: user!.profile!.tags),
                  const SizedBox(height: 16),
                ],
                _StatsSection(),
                const SizedBox(height: 16),
                _QuickActions(user: user, role: role),
                const SizedBox(height: 16),
                if ((user?.profile?.timeline ?? []).isNotEmpty) ...[
                  _TimelineSection(events: user!.profile!.timeline),
                  const SizedBox(height: 16),
                ],
                _SettingsSection(ref: ref),
                const SizedBox(height: 80),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileAppBar extends StatelessWidget {
  const _ProfileAppBar({required this.user, required this.role});
  final User? user;
  final UserRole role;

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 280,
      pinned: true,
      backgroundColor: AppColors.primary,
      actions: [
        IconButton(
          icon: const Icon(Icons.edit_rounded, color: Colors.white),
          onPressed: () => context.push('/profile/edit'),
        ),
        const SizedBox(width: 8),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(gradient: AppColors.gradientPrimary),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Decorative circles
              Positioned(
                right: -40,
                top: -40,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.06),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Positioned(
                left: -20,
                bottom: 40,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.04),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Avatar
                      UserAvatar(
                        name: user?.nickname ?? '?',
                        avatarUrl: user?.avatarUrl,
                        size: 88,
                        showBorder: true,
                      )
                          .animate()
                          .scale(duration: 400.ms, curve: Curves.elasticOut),
                      const SizedBox(height: 14),
                      // Name
                      Text(
                        user?.nickname ?? '加载中…',
                        style: AppTextStyles.headlineMedium.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      // Role badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _roleIcon(role),
                              size: 13,
                              color: Colors.white.withOpacity(0.9),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              role.displayName,
                              style: AppTextStyles.labelMedium.copyWith(
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (user?.profile?.major != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          user!.profile!.major!,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: Colors.white.withOpacity(0.8),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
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

  IconData _roleIcon(UserRole role) => switch (role) {
    UserRole.superAdmin => Icons.admin_panel_settings_rounded,
    UserRole.adminL2 => Icons.manage_accounts_rounded,
    UserRole.adminL1 => Icons.verified_user_rounded,
    UserRole.classOfficer => Icons.star_rounded,
    UserRole.member => Icons.person_rounded,
  };
}

class _BioSection extends StatelessWidget {
  const _BioSection({required this.bio});
  final String bio;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppColors.shadowCard,
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.person_outline_rounded, size: 16, color: AppColors.primary),
              const SizedBox(width: 6),
              Text('关于我', style: AppTextStyles.titleMedium),
            ],
          ),
          const SizedBox(height: 10),
          Text(bio, style: AppTextStyles.bodyMedium.copyWith(height: 1.7)),
        ],
      ),
    ).animate().fadeIn(delay: 100.ms);
  }
}

class _TagsSection extends StatelessWidget {
  const _TagsSection({required this.tags});
  final List<String> tags;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppColors.shadowCard,
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.label_outline_rounded, size: 16, color: AppColors.primary),
              const SizedBox(width: 6),
              Text('我的标签', style: AppTextStyles.titleMedium),
            ],
          ),
          const SizedBox(height: 10),
          TagList(tags: tags),
        ],
      ),
    ).animate().fadeIn(delay: 150.ms);
  }
}

class _StatsSection extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(userStatsProvider);

    return statsAsync.when(
      data: (stats) => _buildCard(
        floorCount: (stats['floorCount'] as num?)?.toString() ?? '0',
        activityCount: (stats['activityCount'] as num?)?.toString() ?? '0',
        likeCount: (stats['likeCount'] as num?)?.toString() ?? '0',
        days: (stats['daysSinceJoined'] as num?)?.toString() ?? '0',
      ),
      loading: () => _buildCard(
        floorCount: '-', activityCount: '-', likeCount: '-', days: '-',
      ),
      error: (_, __) => _buildCard(
        floorCount: '0', activityCount: '0', likeCount: '0', days: '0',
      ),
    );
  }

  Widget _buildCard({
    required String floorCount,
    required String activityCount,
    required String likeCount,
    required String days,
  }) {
    return GradientCard(
      gradient: AppColors.gradientPrimary,
      borderRadius: 16,
      padding: const EdgeInsets.all(20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _StatItem(value: floorCount, label: '参与楼层'),
          _Divider(),
          _StatItem(value: activityCount, label: '发起活动'),
          _Divider(),
          _StatItem(value: likeCount, label: '获得点赞'),
          _Divider(),
          _StatItem(value: days, label: '天'),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms);
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: AppTextStyles.headlineMedium.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          label,
          style: AppTextStyles.caption.copyWith(color: Colors.white.withOpacity(0.8)),
        ),
      ],
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 32,
      color: Colors.white.withOpacity(0.3),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.user, required this.role});
  final User? user;
  final UserRole role;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppColors.shadowCard,
      ),
      child: Column(
        children: [
          _ActionItem(
            icon: Icons.people_rounded,
            label: '班级成员',
            color: AppColors.primary,
            onTap: () => context.push('/members'),
          ),
          const Divider(height: 1, indent: 52),
          _ActionItem(
            icon: Icons.menu_book_rounded,
            label: '我的楼层',
            color: AppColors.diary,
            onTap: () {},
          ),
          const Divider(height: 1, indent: 52),
          _ActionItem(
            icon: Icons.sports_basketball_rounded,
            label: '我发起的活动',
            color: AppColors.activity,
            onTap: () {},
          ),
          const Divider(height: 1, indent: 52),
          _ActionItem(
            icon: Icons.cake_rounded,
            label: '我的生日祝福',
            color: AppColors.birthday,
            onTap: () {},
          ),
          if (role.canPublishDirect) ...[
            const Divider(height: 1, indent: 52),
            _ActionItem(
              icon: Icons.admin_panel_settings_rounded,
              label: '管理面板',
              color: AppColors.treeHole,
              onTap: () => context.push('/admin'),
              showBadge: true,
            ),
          ],
        ],
      ),
    ).animate().fadeIn(delay: 250.ms);
  }
}

class _ActionItem extends StatelessWidget {
  const _ActionItem({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.showBadge = false,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final bool showBadge;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 18, color: color),
      ),
      title: Text(label, style: AppTextStyles.bodyMedium),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showBadge)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.error,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text('3', style: AppTextStyles.badge),
            ),
          if (showBadge) const SizedBox(width: 8),
          const Icon(Icons.chevron_right_rounded,
              size: 18, color: AppColors.textTertiary),
        ],
      ),
    );
  }
}

class _TimelineSection extends StatelessWidget {
  const _TimelineSection({required this.events});
  final List<TimelineEvent> events;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppColors.shadowCard,
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.timeline_rounded, size: 16, color: AppColors.primary),
              const SizedBox(width: 6),
              Text('个人时间轴', style: AppTextStyles.titleMedium),
            ],
          ),
          const SizedBox(height: 14),
          ...events.asMap().entries.map((entry) {
            final (i, event) = (entry.key, entry.value);
            return _TimelineEventItem(
              event: event,
              isLast: i == events.length - 1,
            );
          }),
        ],
      ),
    ).animate().fadeIn(delay: 300.ms);
  }
}

class _TimelineEventItem extends StatelessWidget {
  const _TimelineEventItem({required this.event, required this.isLast});
  final TimelineEvent event;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 1.5,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    color: AppColors.primaryContainer,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(event.title, style: AppTextStyles.titleMedium),
                  Text(
                    '${event.date.year}-${event.date.month.toString().padLeft(2, '0')}-${event.date.day.toString().padLeft(2, '0')}',
                    style: AppTextStyles.caption,
                  ),
                  if (event.description != null) ...[
                    const SizedBox(height: 2),
                    Text(event.description!, style: AppTextStyles.bodySmall),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({required this.ref});
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppColors.shadowCard,
      ),
      child: Column(
        children: [
          _ActionItem(
            icon: Icons.notifications_outlined,
            label: '通知设置',
            color: AppColors.info,
            onTap: () {},
          ),
          const Divider(height: 1, indent: 52),
          _ActionItem(
            icon: Icons.privacy_tip_outlined,
            label: '隐私设置',
            color: AppColors.textSecondary,
            onTap: () {},
          ),
          const Divider(height: 1, indent: 52),
          _ActionItem(
            icon: Icons.info_outline_rounded,
            label: '关于英才回响',
            color: AppColors.primary,
            onTap: () => context.push('/about'),
          ),
          const Divider(height: 1, indent: 52),
          ListTile(
            onTap: () => _confirmLogout(context, ref),
            leading: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.errorContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.logout_rounded, size: 18, color: AppColors.error),
            ),
            title: Text(
              '退出登录',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.error),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 350.ms);
  }

  void _confirmLogout(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('退出登录'),
        content: const Text('确认要退出登录吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ref.read(authStateNotifierProvider.notifier).logout();
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('退出'),
          ),
        ],
      ),
    );
  }
}
