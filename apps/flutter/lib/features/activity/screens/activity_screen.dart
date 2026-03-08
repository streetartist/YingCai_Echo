import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/network/api_service.dart';
import '../../../shared/models/content.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../shared/providers/activity_provider.dart';
import '../../../shared/widgets/user_avatar.dart';
import '../../../shared/widgets/empty_state.dart';

class ActivityScreen extends ConsumerStatefulWidget {
  const ActivityScreen({super.key});

  @override
  ConsumerState<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends ConsumerState<ActivityScreen> {
  ActivityType? _filter;

  @override
  Widget build(BuildContext context) {
    final params = (1, _filter?.name.toUpperCase(), 'OPEN');
    final activitiesAsync = ref.watch(activitiesProvider(params));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          _ActivityAppBar(),
          SliverToBoxAdapter(child: _FilterBar(
            selected: _filter,
            onChanged: (t) => setState(() => _filter = t),
          )),
          activitiesAsync.when(
            data: (paged) {
              if (paged.items.isEmpty) {
                return const SliverToBoxAdapter(
                  child: EmptyState(
                    icon: Icons.sports_rounded,
                    title: '暂无活动',
                    description: '来发起第一个活动吧',
                  ),
                );
              }
              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, i) => _ActivityCard(
                      activity: paged.items[i],
                      onRefresh: () => ref.invalidate(activitiesProvider(params)),
                    )
                        .animate()
                        .fadeIn(delay: Duration(milliseconds: 60 * i))
                        .slideY(begin: 0.1, delay: Duration(milliseconds: 60 * i)),
                    childCount: paged.items.length,
                  ),
                ),
              );
            },
            loading: () => const SliverToBoxAdapter(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(48),
                  child: CircularProgressIndicator(),
                ),
              ),
            ),
            error: (e, _) => SliverToBoxAdapter(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    children: [
                      const Icon(Icons.error_outline, size: 40, color: AppColors.error),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: () => ref.invalidate(activitiesProvider(params)),
                        child: const Text('重试'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateSheet(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('发起活动'),
        backgroundColor: AppColors.activity,
      ),
    );
  }

  void _showCreateSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CreateActivitySheet(
        onCreated: () => ref.invalidate(activitiesProvider((1, null, 'OPEN'))),
      ),
    );
  }
}

class _ActivityAppBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 160,
      pinned: true,
      backgroundColor: AppColors.activity,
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
          decoration: const BoxDecoration(gradient: AppColors.gradientWarm),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    '🏃 活动广场',
                    style: AppTextStyles.headlineLarge.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    '约饭、打球、学习，一起来',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: Colors.white.withOpacity(0.85),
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

class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.selected, required this.onChanged});
  final ActivityType? selected;
  final ValueChanged<ActivityType?> onChanged;

  static const _types = [
    (type: null, label: '全部', emoji: '🌟'),
    (type: ActivityType.meal, label: '约饭', emoji: '🍜'),
    (type: ActivityType.sport, label: '篮球', emoji: '🏀'),
    (type: ActivityType.running, label: '跑步', emoji: '🏃'),
    (type: ActivityType.study, label: '学习', emoji: '📚'),
    (type: ActivityType.other, label: '其他', emoji: '🎯'),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
        itemCount: _types.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final item = _types[i];
          final isSelected = item.type == selected;
          return GestureDetector(
            onTap: () => onChanged(item.type),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.activity : AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                boxShadow: isSelected ? AppColors.shadowSmall : AppColors.shadowCard,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(item.emoji, style: const TextStyle(fontSize: 14)),
                  const SizedBox(width: 6),
                  Text(
                    item.label,
                    style: AppTextStyles.labelMedium.copyWith(
                      color: isSelected ? Colors.white : AppColors.textPrimary,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ActivityCard extends ConsumerStatefulWidget {
  const _ActivityCard({required this.activity, required this.onRefresh});
  final Activity activity;
  final VoidCallback onRefresh;

  @override
  ConsumerState<_ActivityCard> createState() => _ActivityCardState();
}

class _ActivityCardState extends ConsumerState<_ActivityCard> {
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

  @override
  Widget build(BuildContext context) {
    final activity = widget.activity;
    final currentUser = ref.watch(currentUserProvider);
    final isOrganizer = currentUser != null && activity.organizer.id == currentUser.id;
    final color = _typeColor[activity.type] ?? AppColors.activity;
    final emoji = _typeEmoji[activity.type] ?? '🎯';
    final progress = activity.currentParticipants / activity.maxParticipants;
    final isFull = activity.status == ActivityStatus.full || activity.isFull;
    final isCancelled = activity.status == ActivityStatus.cancelled;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: AppColors.shadowCard,
        border: activity.isJoined
            ? Border.all(color: color.withOpacity(0.4))
            : null,
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: Text(emoji, style: const TextStyle(fontSize: 28)),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(activity.title, style: AppTextStyles.titleLarge),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.access_time_rounded,
                            size: 13, color: AppColors.textSecondary),
                        const SizedBox(width: 4),
                        Text(
                          DateFormat('MM-dd HH:mm').format(activity.activityTime),
                          style: AppTextStyles.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(Icons.place_rounded,
                            size: 13, color: AppColors.textSecondary),
                        const SizedBox(width: 4),
                        Text(activity.location, style: AppTextStyles.bodySmall),
                      ],
                    ),
                  ],
                ),
              ),
              if (activity.isJoined)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '已加入',
                    style: AppTextStyles.labelSmall.copyWith(color: color),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            activity.description,
            style: AppTextStyles.bodySmall,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              UserAvatar(
                name: activity.organizer.nickname,
                avatarUrl: activity.organizer.avatarUrl,
                size: 22,
              ),
              const SizedBox(width: 6),
              Text(
                activity.organizer.nickname,
                style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(width: 4),
              Text('发起', style: AppTextStyles.caption),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${activity.currentParticipants}/${activity.maxParticipants} 人',
                          style: AppTextStyles.labelMedium.copyWith(
                            color: isFull ? AppColors.error : color,
                          ),
                        ),
                        Text(
                          isFull ? '已满' : '还差 ${activity.maxParticipants - activity.currentParticipants} 人',
                          style: AppTextStyles.labelSmall.copyWith(
                            color: isFull ? AppColors.error : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: progress,
                        backgroundColor: color.withOpacity(0.1),
                        valueColor: AlwaysStoppedAnimation(
                          isFull ? AppColors.error : color,
                        ),
                        minHeight: 5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              if (isOrganizer && !isCancelled)
                ElevatedButton(
                  onPressed: _isCancelling ? null : _cancelActivity,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.errorContainer,
                    foregroundColor: AppColors.error,
                    minimumSize: const Size(72, 38),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: _isCancelling
                      ? const SizedBox(
                          width: 16, height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('取消活动'),
                )
              else if (!isOrganizer && !isCancelled)
                ElevatedButton(
                  onPressed: (isFull || _isJoining) ? null : _toggleJoin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isFull
                        ? AppColors.surfaceVariant
                        : activity.isJoined
                            ? color.withOpacity(0.2)
                            : color,
                    foregroundColor: isFull
                        ? AppColors.textTertiary
                        : activity.isJoined
                            ? color
                            : Colors.white,
                    minimumSize: const Size(72, 38),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: _isJoining
                      ? const SizedBox(
                          width: 16, height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          isFull ? '已满' : activity.isJoined ? '退出' : '参加',
                          style: AppTextStyles.labelMedium,
                        ),
                )
              else if (isCancelled)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text('已取消', style: AppTextStyles.labelMedium.copyWith(color: AppColors.textTertiary)),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _toggleJoin() async {
    setState(() => _isJoining = true);
    try {
      final api = ref.read(apiServiceProvider);
      if (widget.activity.isJoined) {
        await api.leaveActivity(widget.activity.id);
      } else {
        await api.joinActivity(widget.activity.id);
      }
      widget.onRefresh();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: const Text('操作失败，请稍后再试'), backgroundColor: Colors.red.shade600),
        );
      }
    } finally {
      if (mounted) setState(() => _isJoining = false);
    }
  }

  Future<void> _cancelActivity() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('取消活动'),
        content: const Text('确认取消这个活动？取消后参与者将收到通知。'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('返回')),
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
      await ref.read(apiServiceProvider).cancelActivity(widget.activity.id);
      widget.onRefresh();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: const Text('取消失败，请稍后再试'), backgroundColor: Colors.red.shade600),
        );
      }
    } finally {
      if (mounted) setState(() => _isCancelling = false);
    }
  }
}

class _CreateActivitySheet extends ConsumerStatefulWidget {
  const _CreateActivitySheet({required this.onCreated});
  final VoidCallback onCreated;

  @override
  ConsumerState<_CreateActivitySheet> createState() => _CreateActivitySheetState();
}

class _CreateActivitySheetState extends ConsumerState<_CreateActivitySheet> {
  ActivityType _type = ActivityType.meal;
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _locationController = TextEditingController();
  DateTime? _activityTime;
  int _maxPeople = 6;
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      minChildSize: 0.6,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: ListView(
            controller: scrollController,
            padding: const EdgeInsets.all(24),
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.outline,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text('发起活动', style: AppTextStyles.headlineSmall),
              const SizedBox(height: 20),
              // Type selector
              Text('活动类型', style: AppTextStyles.titleMedium),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                children: ActivityType.values.map((type) {
                  const emojis = {
                    ActivityType.meal: '🍜',
                    ActivityType.sport: '🏀',
                    ActivityType.running: '🏃',
                    ActivityType.study: '📚',
                    ActivityType.other: '🎯',
                  };
                  const labels = {
                    ActivityType.meal: '约饭',
                    ActivityType.sport: '篮球',
                    ActivityType.running: '跑步',
                    ActivityType.study: '学习',
                    ActivityType.other: '其他',
                  };
                  final isSelected = _type == type;
                  return GestureDetector(
                    onTap: () => setState(() => _type = type),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.activity.withOpacity(0.1)
                            : AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(20),
                        border: isSelected
                            ? Border.all(color: AppColors.activity)
                            : null,
                      ),
                      child: Text(
                        '${emojis[type]} ${labels[type]}',
                        style: AppTextStyles.labelMedium.copyWith(
                          color: isSelected ? AppColors.activity : AppColors.textPrimary,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              Text('活动标题', style: AppTextStyles.titleMedium),
              const SizedBox(height: 8),
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(hintText: '简短描述一下活动'),
              ),
              const SizedBox(height: 16),
              Text('活动详情', style: AppTextStyles.titleMedium),
              const SizedBox(height: 8),
              TextField(
                controller: _descController,
                decoration: const InputDecoration(hintText: '时间、地点、要求等'),
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              Text('地点', style: AppTextStyles.titleMedium),
              const SizedBox(height: 8),
              TextField(
                controller: _locationController,
                decoration: const InputDecoration(hintText: '活动地点'),
              ),
              const SizedBox(height: 16),
              // Time picker
              Text('活动时间', style: AppTextStyles.titleMedium),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _pickDateTime,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.outline),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.calendar_today_outlined, size: 18, color: AppColors.textSecondary),
                      const SizedBox(width: 10),
                      Text(
                        _activityTime != null
                            ? DateFormat('yyyy-MM-dd HH:mm').format(_activityTime!)
                            : '选择活动时间',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: _activityTime != null ? AppColors.textPrimary : AppColors.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Text('人数上限', style: AppTextStyles.titleMedium),
                  const Spacer(),
                  IconButton(
                    onPressed: _maxPeople > 2 ? () => setState(() => _maxPeople--) : null,
                    icon: const Icon(Icons.remove_circle_outline_rounded),
                    color: AppColors.primary,
                  ),
                  SizedBox(
                    width: 36,
                    child: Text(
                      '$_maxPeople',
                      style: AppTextStyles.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  IconButton(
                    onPressed: _maxPeople < 50 ? () => setState(() => _maxPeople++) : null,
                    icon: const Icon(Icons.add_circle_outline_rounded),
                    color: AppColors.primary,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.activity,
                  minimumSize: const Size(double.infinity, 52),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 20, height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(Colors.white)),
                      )
                    : const Text('发布活动'),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(hours: 2)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(DateTime.now().add(const Duration(hours: 2))),
    );
    if (time == null || !mounted) return;
    setState(() {
      _activityTime = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  Future<void> _submit() async {
    final title = _titleController.text.trim();
    final desc = _descController.text.trim();
    final location = _locationController.text.trim();
    if (title.isEmpty || desc.isEmpty || location.isEmpty || _activityTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请填写所有必填信息')),
      );
      return;
    }
    setState(() => _isLoading = true);
    try {
      await ref.read(apiServiceProvider).createActivity({
        'title': title,
        'description': desc,
        'location': location,
        'startTime': _activityTime!.toIso8601String(),
        'maxParticipants': _maxPeople,
        'type': _type.name.toUpperCase(),
      });
      if (mounted) {
        Navigator.pop(context);
        widget.onCreated();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('发布失败，请稍后再试'), backgroundColor: Colors.red.shade600),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
