import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/providers/admin_provider.dart';
import '../../../shared/widgets/user_avatar.dart';

class MembersScreen extends ConsumerStatefulWidget {
  const MembersScreen({super.key});

  @override
  ConsumerState<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends ConsumerState<MembersScreen> {
  final _searchController = TextEditingController();
  String? _keyword;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final membersAsync = ref.watch(membersProvider(_keyword));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 140,
            pinned: true,
            backgroundColor: AppColors.primary,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: CircleAvatar(
                backgroundColor: Colors.white.withOpacity(0.2),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_rounded, size: 18, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(gradient: AppColors.gradientPrimary),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 56, 20, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          '班级成员',
                          style: AppTextStyles.headlineLarge.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        membersAsync.maybeWhen(
                          data: (data) => Text(
                            '共 ${data['total']} 位同学',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: Colors.white.withOpacity(0.85),
                            ),
                          ),
                          orElse: () => const SizedBox.shrink(),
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
          ),

          // 搜索框
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: '搜索昵称、专业…',
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  suffixIcon: _keyword != null
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _keyword = null);
                          },
                        )
                      : null,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                ),
                onSubmitted: (v) => setState(() => _keyword = v.trim().isEmpty ? null : v.trim()),
                textInputAction: TextInputAction.search,
              ),
            ),
          ),

          // 列表
          membersAsync.when(
            data: (data) {
              final items = data['items'] as List<Map<String, dynamic>>;
              if (items.isEmpty) {
                return const SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.people_outline_rounded, size: 64, color: AppColors.textTertiary),
                        SizedBox(height: 12),
                        Text('没有找到成员', style: AppTextStyles.bodyMedium),
                      ],
                    ),
                  ),
                );
              }
              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 80),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, i) => _MemberCard(member: items[i])
                        .animate()
                        .fadeIn(delay: Duration(milliseconds: 40 * i))
                        .slideY(begin: 0.05, delay: Duration(milliseconds: 40 * i)),
                    childCount: items.length,
                  ),
                ),
              );
            },
            loading: () => const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (_, __) => const SliverFillRemaining(
              child: Center(child: Text('加载失败，请重试')),
            ),
          ),
        ],
      ),
    );
  }
}

class _MemberCard extends StatelessWidget {
  const _MemberCard({required this.member});
  final Map<String, dynamic> member;

  @override
  Widget build(BuildContext context) {
    final nickname = member['nickname'] as String? ?? '';
    final avatarUrl = member['avatarUrl'] as String?;
    final role = member['role'] as String? ?? 'MEMBER';
    final profile = member['profile'] as Map<String, dynamic>?;
    final major = profile?['major'] as String?;
    final bio = profile?['bio'] as String?;
    final tags = (profile?['tags'] as List?)?.cast<String>() ?? [];

    final roleLabel = _roleLabel(role);
    final roleColor = _roleColor(role);

    return GestureDetector(
      onTap: () => context.push('/user-profile/${member['id']}'),
      child: Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppColors.shadowCard,
      ),
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          UserAvatar(name: nickname, avatarUrl: avatarUrl, size: 50),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(nickname, style: AppTextStyles.titleMedium),
                    const SizedBox(width: 6),
                    if (role != 'MEMBER')
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: roleColor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          roleLabel,
                          style: AppTextStyles.badge.copyWith(color: roleColor),
                        ),
                      ),
                  ],
                ),
                if (major != null) ...[
                  const SizedBox(height: 2),
                  Text(major, style: AppTextStyles.caption),
                ],
                if (bio != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    bio,
                    style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                if (tags.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    children: tags.take(3).map((t) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(t, style: AppTextStyles.badge.copyWith(color: AppColors.primary)),
                    )).toList(),
                  ),
                ],
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.textTertiary),
        ],
      ),
    ),
    );
  }

  String _roleLabel(String role) => switch (role) {
    'SUPER_ADMIN' => '超级管理员',
    'ADMIN_L2' => '高级管理员',
    'ADMIN_L1' => '管理员',
    'CLASS_OFFICER' => '班委',
    _ => '成员',
  };

  Color _roleColor(String role) => switch (role) {
    'SUPER_ADMIN' || 'ADMIN_L2' => AppColors.error,
    'ADMIN_L1' => AppColors.warning,
    'CLASS_OFFICER' => AppColors.primary,
    _ => AppColors.textSecondary,
  };
}
