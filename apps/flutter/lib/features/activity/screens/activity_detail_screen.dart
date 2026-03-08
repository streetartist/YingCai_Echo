import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/network/api_service.dart';
import '../../../shared/models/content.dart';
import '../../../shared/models/user.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../shared/widgets/user_avatar.dart';
import '../providers/activity_detail_provider.dart';

class ActivityDetailScreen extends ConsumerStatefulWidget {
  const ActivityDetailScreen({super.key, required this.activityId});
  final int activityId;

  @override
  ConsumerState<ActivityDetailScreen> createState() =>
      _ActivityDetailScreenState();
}

class _ActivityDetailScreenState extends ConsumerState<ActivityDetailScreen> {
  bool _isJoining = false;
  bool _isCancelling = false;

  static const _typeEmoji = {
    ActivityType.meal: '🍜',
    ActivityType.sport: '🏀',
    ActivityType.running: '🏃',
    ActivityType.study: '📚',
    ActivityType.other: '🎯',
  };

  static const _typeColor = {
    ActivityType.meal: AppColors.secondary,
    ActivityType.sport: AppColors.diary,
    ActivityType.running: AppColors.tertiary,
    ActivityType.study: AppColors.primary,
    ActivityType.other: AppColors.activity,
  };

  static const _typeLabel = {
    ActivityType.meal: '约饭',
    ActivityType.sport: '篮球',
    ActivityType.running: '跑步',
    ActivityType.study: '学习',
    ActivityType.other: '其他',
  };

  void _invalidate() {
    ref.invalidate(activityDetailProvider(widget.activityId));
    ref.invalidate(activityParticipantsProvider(widget.activityId));
  }

  Future<void> _toggleJoin(Activity activity) async {
    setState(() => _isJoining = true);
    try {
      final api = ref.read(apiServiceProvider);
      if (activity.isJoined) {
        await api.leaveActivity(activity.id);
      } else {
        await api.joinActivity(activity.id);
      }
      _invalidate();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('操作失败，请稍后再试'),
            backgroundColor: Colors.red.shade600,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isJoining = false);
    }
  }

  Future<void> _cancelActivity(Activity activity) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('取消活动'),
        content: const Text('确认取消这个活动？取消后参与者将收到通知。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('返回'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('确认取消'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _isCancelling = true);
    try {
      await ref.read(apiServiceProvider).cancelActivity(activity.id);
      _invalidate();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('取消失败，请稍后再试'),
            backgroundColor: Colors.red.shade600,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isCancelling = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final activityAsync = ref.watch(activityDetailProvider(widget.activityId));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: activityAsync.when(
        data: (activity) => _buildContent(activity),
        loading: () => const Scaffold(
          backgroundColor: AppColors.background,
          body: Center(child: CircularProgressIndicator()),
        ),
        error: (e, _) => Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_rounded,
                  color: AppColors.textPrimary),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline,
                    size: 48, color: AppColors.error),
                const SizedBox(height: 12),
                Text('加载失败', style: AppTextStyles.titleLarge),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: _invalidate,
                  child: const Text('重试'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(Activity activity) {
    final currentUser = ref.watch(currentUserProvider);
    final isOrganizer =
        currentUser != null && activity.organizer.id == currentUser.id;
    final color = _typeColor[activity.type] ?? AppColors.activity;
    final emoji = _typeEmoji[activity.type] ?? '🎯';
    final typeLabel = _typeLabel[activity.type] ?? '其他';
    final isFull =
        activity.status == ActivityStatus.full || activity.isFull;
    final isCancelled = activity.status == ActivityStatus.cancelled;
    final progress = activity.maxParticipants > 0
        ? (activity.currentParticipants / activity.maxParticipants)
            .clamp(0.0, 1.0)
        : 0.0;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // ── SliverAppBar ──────────────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: AppColors.activity,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: CircleAvatar(
                backgroundColor: Colors.white.withOpacity(0.2),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_rounded,
                      size: 18, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                    gradient: AppColors.gradientWarm),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 60, 20, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.25),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '$emoji $typeLabel',
                                style: AppTextStyles.labelMedium.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            if (isCancelled) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.25),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '已取消',
                                  style: AppTextStyles.labelMedium.copyWith(
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          activity.title,
                          style: AppTextStyles.headlineMedium.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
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
                  borderRadius:
                      BorderRadius.vertical(top: Radius.circular(20)),
                ),
              ),
            ),
          ),

          // ── Body ──────────────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Info card
                  _InfoCard(
                    activity: activity,
                    color: color,
                    progress: progress,
                    isFull: isFull,
                  ),
                  const SizedBox(height: 16),

                  // Description
                  _SectionCard(
                    title: '活动详情',
                    child: Text(
                      activity.description,
                      style: AppTextStyles.bodyMedium,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Organizer
                  _SectionCard(
                    title: '发起人',
                    child: _OrganizerRow(organizer: activity.organizer),
                  ),
                  const SizedBox(height: 16),

                  // Participants
                  _ParticipantsSection(activityId: activity.id),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),

      // ── Bottom Action Bar ────────────────────────────────────────────────
      bottomNavigationBar: _BottomBar(
        activity: activity,
        isOrganizer: isOrganizer,
        isFull: isFull,
        isCancelled: isCancelled,
        color: color,
        isJoining: _isJoining,
        isCancelling: _isCancelling,
        onJoinLeave: () => _toggleJoin(activity),
        onCancel: () => _cancelActivity(activity),
      ),
    );
  }
}

// ── Info Card ────────────────────────────────────────────────────────────────

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.activity,
    required this.color,
    required this.progress,
    required this.isFull,
  });

  final Activity activity;
  final Color color;
  final double progress;
  final bool isFull;

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('yyyy年MM月dd日 HH:mm');

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: AppColors.shadowCard,
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        children: [
          _InfoRow(
            icon: Icons.access_time_rounded,
            iconColor: AppColors.primary,
            label: fmt.format(activity.activityTime),
          ),
          const SizedBox(height: 12),
          _InfoRow(
            icon: Icons.place_rounded,
            iconColor: AppColors.secondary,
            label: activity.location.isNotEmpty ? activity.location : '未填写',
          ),
          const SizedBox(height: 16),
          // Participants progress
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.people_rounded,
                      size: 16, color: AppColors.textSecondary),
                  const SizedBox(width: 6),
                  Text(
                    '参与人数',
                    style: AppTextStyles.labelMedium,
                  ),
                ],
              ),
              Text(
                '${activity.currentParticipants} / ${activity.maxParticipants} 人',
                style: AppTextStyles.labelMedium.copyWith(
                  color: isFull ? AppColors.error : color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: color.withOpacity(0.1),
              valueColor: AlwaysStoppedAnimation(
                isFull ? AppColors.error : color,
              ),
              minHeight: 7,
            ),
          ),
          if (!isFull) ...[
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                '还差 ${activity.maxParticipants - activity.currentParticipants} 人',
                style: AppTextStyles.labelSmall,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.iconColor,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: iconColor),
        const SizedBox(width: 10),
        Expanded(
          child: Text(label, style: AppTextStyles.bodyMedium),
        ),
      ],
    );
  }
}

// ── Section Card ─────────────────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: AppColors.shadowCard,
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.titleMedium),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

// ── Organizer Row ─────────────────────────────────────────────────────────────

class _OrganizerRow extends StatelessWidget {
  const _OrganizerRow({required this.organizer});
  final User organizer;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        UserAvatar(
          name: organizer.nickname,
          avatarUrl: organizer.avatarUrl,
          size: 44,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(organizer.nickname, style: AppTextStyles.titleLarge),
              const SizedBox(height: 2),
              _RoleBadge(role: organizer.role),
            ],
          ),
        ),
      ],
    );
  }
}

class _RoleBadge extends StatelessWidget {
  const _RoleBadge({required this.role});
  final UserRole role;

  Color get _badgeColor => switch (role) {
        UserRole.superAdmin => AppColors.error,
        UserRole.adminL2 => AppColors.treeHole,
        UserRole.adminL1 => AppColors.primary,
        UserRole.classOfficer => AppColors.secondary,
        UserRole.member => AppColors.textSecondary,
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: _badgeColor.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        role.displayName,
        style: AppTextStyles.caption.copyWith(
          color: _badgeColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

// ── Participants Section ──────────────────────────────────────────────────────

class _ParticipantsSection extends ConsumerWidget {
  const _ParticipantsSection({required this.activityId});
  final int activityId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final participantsAsync =
        ref.watch(activityParticipantsProvider(activityId));

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: AppColors.shadowCard,
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          participantsAsync.when(
            data: (participants) => Text(
              '参与者（${participants.length}）',
              style: AppTextStyles.titleMedium,
            ),
            loading: () => Text('参与者', style: AppTextStyles.titleMedium),
            error: (_, __) =>
                Text('参与者', style: AppTextStyles.titleMedium),
          ),
          const SizedBox(height: 12),
          participantsAsync.when(
            data: (participants) {
              if (participants.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(Icons.people_outline_rounded,
                            size: 36, color: AppColors.textTertiary),
                        const SizedBox(height: 8),
                        Text(
                          '还没有人参加，快来第一个！',
                          style: AppTextStyles.bodySmall,
                        ),
                      ],
                    ),
                  ),
                );
              }
              return _ParticipantList(participants: participants);
            },
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
            error: (e, _) => Center(
              child: Column(
                children: [
                  const Icon(Icons.error_outline,
                      size: 32, color: AppColors.error),
                  const SizedBox(height: 8),
                  Text('加载失败', style: AppTextStyles.bodySmall),
                  TextButton(
                    onPressed: () =>
                        ref.invalidate(activityParticipantsProvider(activityId)),
                    child: const Text('重试'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ParticipantList extends StatelessWidget {
  const _ParticipantList({required this.participants});
  final List<Map<String, dynamic>> participants;

  @override
  Widget build(BuildContext context) {
    // Show up to 8 in a horizontal wrap of avatar+name columns, then a "+N" overflow
    const maxVisible = 8;
    final visible = participants.take(maxVisible).toList();
    final extra = participants.length > maxVisible
        ? participants.length - maxVisible
        : 0;

    return Wrap(
      spacing: 16,
      runSpacing: 14,
      children: [
        for (final p in visible)
          _ParticipantChip(
            nickname: (p['nickname'] as String?) ?? '同学',
            avatarUrl: p['avatarUrl'] as String?,
          ),
        if (extra > 0)
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primaryContainer,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: Center(
                  child: Text(
                    '+$extra',
                    style: AppTextStyles.labelSmall.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text('更多', style: AppTextStyles.caption),
            ],
          ),
      ],
    );
  }
}

class _ParticipantChip extends StatelessWidget {
  const _ParticipantChip({required this.nickname, this.avatarUrl});
  final String nickname;
  final String? avatarUrl;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        UserAvatar(name: nickname, avatarUrl: avatarUrl, size: 40),
        const SizedBox(height: 4),
        SizedBox(
          width: 48,
          child: Text(
            nickname,
            style: AppTextStyles.caption,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}

// ── Bottom Bar ────────────────────────────────────────────────────────────────

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.activity,
    required this.isOrganizer,
    required this.isFull,
    required this.isCancelled,
    required this.color,
    required this.isJoining,
    required this.isCancelling,
    required this.onJoinLeave,
    required this.onCancel,
  });

  final Activity activity;
  final bool isOrganizer;
  final bool isFull;
  final bool isCancelled;
  final Color color;
  final bool isJoining;
  final bool isCancelling;
  final VoidCallback onJoinLeave;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1A1D3A).withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(20, 12, 20, 12 + bottomPadding),
      child: _buildButton(context),
    );
  }

  Widget _buildButton(BuildContext context) {
    if (isCancelled) {
      return SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton(
          onPressed: null,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.surfaceVariant,
            disabledBackgroundColor: AppColors.surfaceVariant,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: Text(
            '活动已取消',
            style: AppTextStyles.buttonText.copyWith(
              color: AppColors.textTertiary,
            ),
          ),
        ),
      );
    }

    if (isOrganizer) {
      return SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton(
          onPressed: isCancelling ? null : onCancel,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.errorContainer,
            foregroundColor: AppColors.error,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: isCancelling
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(
                  '取消活动',
                  style: AppTextStyles.buttonText.copyWith(
                    color: AppColors.error,
                  ),
                ),
        ),
      );
    }

    if (isFull && !activity.isJoined) {
      return SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton(
          onPressed: null,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.surfaceVariant,
            disabledBackgroundColor: AppColors.surfaceVariant,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: Text(
            '已满员',
            style: AppTextStyles.buttonText.copyWith(
              color: AppColors.textTertiary,
            ),
          ),
        ),
      );
    }

    // Join / Leave
    final isJoined = activity.isJoined;
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: isJoining ? null : onJoinLeave,
        style: ElevatedButton.styleFrom(
          backgroundColor:
              isJoined ? color.withOpacity(0.15) : color,
          foregroundColor: isJoined ? color : Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: isJoined
                ? BorderSide(color: color.withOpacity(0.4))
                : BorderSide.none,
          ),
        ),
        child: isJoining
            ? SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation(
                    isJoined ? color : Colors.white,
                  ),
                ),
              )
            : Text(
                isJoined ? '退出活动' : '参加活动',
                style: AppTextStyles.buttonText.copyWith(
                  color: isJoined ? color : Colors.white,
                ),
              ),
      ),
    );
  }
}
