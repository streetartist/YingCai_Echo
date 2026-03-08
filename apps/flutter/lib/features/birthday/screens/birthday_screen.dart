import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/network/api_service.dart';
import '../../../shared/providers/birthday_provider.dart';
import '../../../shared/widgets/user_avatar.dart';
import '../../../shared/widgets/empty_state.dart';

class BirthdayScreen extends ConsumerStatefulWidget {
  const BirthdayScreen({super.key});

  @override
  ConsumerState<BirthdayScreen> createState() => _BirthdayScreenState();
}

class _BirthdayScreenState extends ConsumerState<BirthdayScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [_buildAppBar()],
        body: Column(
          children: [
            _buildTabBar(),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _CalendarTab(
                    focusedDay: _focusedDay,
                    selectedDay: _selectedDay,
                    onDaySelected: (selected, focused) {
                      setState(() {
                        _selectedDay = selected;
                        _focusedDay = focused;
                      });
                    },
                  ),
                  const _UpcomingTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 180,
      pinned: true,
      backgroundColor: AppColors.birthday,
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
          decoration: const BoxDecoration(gradient: AppColors.gradientBirthday),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 60, 20, 36),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Row(
                    children: [
                      const Text('🎂', style: TextStyle(fontSize: 40)),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '生日墙',
                            style: AppTextStyles.headlineLarge.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            '记住每一个重要的日子',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ),
                        ],
                      ),
                    ],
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

  Widget _buildTabBar() {
    return Container(
      color: AppColors.background,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
        child: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: '生日日历'),
            Tab(text: '即将到来'),
          ],
          indicator: UnderlineTabIndicator(
            borderSide: const BorderSide(
              color: AppColors.birthday,
              width: 2.5,
            ),
            borderRadius: BorderRadius.circular(2),
          ),
          labelColor: AppColors.birthday,
          unselectedLabelColor: AppColors.textSecondary,
        ),
      ),
    );
  }
}

class _CalendarTab extends ConsumerWidget {
  const _CalendarTab({
    required this.focusedDay,
    required this.selectedDay,
    required this.onDaySelected,
  });

  final DateTime focusedDay;
  final DateTime selectedDay;
  final Function(DateTime, DateTime) onDaySelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final calendarAsync = ref.watch(birthdayCalendarProvider(focusedDay.month));

    return calendarAsync.when(
      data: (entries) {
        // Build a map of day → list of names
        final Map<int, List<Map<String, dynamic>>> dayMap = {};
        for (final e in entries) {
          final day = e['day'] as int? ?? 0;
          dayMap.putIfAbsent(day, () => []).add(e);
        }

        final selectedPeople = dayMap[selectedDay.day] ?? [];

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                boxShadow: AppColors.shadowCard,
              ),
              child: TableCalendar(
                firstDay: DateTime(2020),
                lastDay: DateTime(2030),
                focusedDay: focusedDay,
                selectedDayPredicate: (day) => isSameDay(day, selectedDay),
                onDaySelected: onDaySelected,
                calendarStyle: CalendarStyle(
                  selectedDecoration: const BoxDecoration(
                    color: AppColors.birthday,
                    shape: BoxShape.circle,
                  ),
                  todayDecoration: BoxDecoration(
                    color: AppColors.birthday.withOpacity(0.3),
                    shape: BoxShape.circle,
                  ),
                  todayTextStyle: const TextStyle(
                    color: AppColors.birthday,
                    fontWeight: FontWeight.w700,
                  ),
                  selectedTextStyle: const TextStyle(color: Colors.white),
                  defaultTextStyle: AppTextStyles.bodyMedium,
                  weekendTextStyle: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.birthday.withOpacity(0.8),
                  ),
                  markerDecoration: const BoxDecoration(
                    color: AppColors.birthday,
                    shape: BoxShape.circle,
                  ),
                  markerSize: 5,
                  markersMaxCount: 3,
                ),
                headerStyle: HeaderStyle(
                  formatButtonVisible: false,
                  titleCentered: true,
                  titleTextStyle: AppTextStyles.titleLarge,
                  leftChevronIcon: const Icon(Icons.chevron_left_rounded, color: AppColors.birthday),
                  rightChevronIcon: const Icon(Icons.chevron_right_rounded, color: AppColors.birthday),
                ),
                daysOfWeekStyle: DaysOfWeekStyle(
                  weekdayStyle: AppTextStyles.labelMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  weekendStyle: AppTextStyles.labelMedium.copyWith(
                    color: AppColors.birthday.withOpacity(0.7),
                  ),
                ),
                eventLoader: (day) => dayMap.containsKey(day.day) ? [day] : [],
              ),
            ),
            const SizedBox(height: 16),
            if (selectedPeople.isNotEmpty) ...[
              Text(
                '${selectedDay.month}月${selectedDay.day}日的寿星',
                style: AppTextStyles.headlineSmall,
              ),
              const SizedBox(height: 12),
              ...selectedPeople.map((person) {
                final name = person['nickname'] as String? ?? '同学';
                final userId = person['userId'] as int? ?? 0;
                final avatarUrl = person['avatarUrl'] as String?;
                final isToday = isSameDay(selectedDay, DateTime.now());
                return _BirthdayPersonCard(
                  userId: userId,
                  name: name,
                  avatarUrl: avatarUrl,
                  isToday: isToday,
                );
              }),
            ],
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 40, color: AppColors.error),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => ref.invalidate(birthdayCalendarProvider(focusedDay.month)),
              child: const Text('重试'),
            ),
          ],
        ),
      ),
    );
  }
}

class _BirthdayPersonCard extends ConsumerWidget {
  const _BirthdayPersonCard({
    required this.userId,
    required this.name,
    this.avatarUrl,
    required this.isToday,
  });

  final int userId;
  final String name;
  final String? avatarUrl;
  final bool isToday;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: isToday ? AppColors.birthdayContainer : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        boxShadow: AppColors.shadowCard,
        border: isToday
            ? Border.all(color: AppColors.birthday.withOpacity(0.3))
            : null,
      ),
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          UserAvatar(name: name, avatarUrl: avatarUrl, size: 48),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(name, style: AppTextStyles.titleMedium),
                    if (isToday) ...[
                      const SizedBox(width: 8),
                      const Text('🎉', style: TextStyle(fontSize: 16)),
                    ],
                  ],
                ),
                Text(
                  isToday ? '今天生日！' : '即将过生日',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.birthday,
                  ),
                ),
              ],
            ),
          ),
          if (userId > 0)
            ElevatedButton(
              onPressed: () => _showWishSheet(context, ref),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.birthday,
                minimumSize: const Size(0, 36),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: const Text('送祝福'),
            ),
        ],
      ),
    );
  }

  void _showWishSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _WishSheet(userId: userId, name: name),
    );
  }
}

class _UpcomingTab extends ConsumerWidget {
  const _UpcomingTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final upcomingAsync = ref.watch(upcomingBirthdaysProvider(30));

    return upcomingAsync.when(
      data: (people) {
        if (people.isEmpty) {
          return const EmptyState(
            icon: Icons.cake_outlined,
            title: '近期没有生日',
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: people.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            final person = people[i];
            final name = person['nickname'] as String? ?? '同学';
            final avatarUrl = person['avatarUrl'] as String?;
            final daysLeft = person['daysLeft'] as int? ?? 0;
            final birthdayStr = person['birthday'] as String?;
            final birthday = birthdayStr != null ? DateTime.tryParse(birthdayStr) : null;

            return _UpcomingCard(
              name: name,
              avatarUrl: avatarUrl,
              daysLeft: daysLeft,
              date: birthday ?? DateTime.now().add(Duration(days: daysLeft)),
            )
                .animate()
                .fadeIn(delay: Duration(milliseconds: 80 * i))
                .slideX(begin: 0.1, delay: Duration(milliseconds: 80 * i));
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 40, color: AppColors.error),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => ref.invalidate(upcomingBirthdaysProvider(30)),
              child: const Text('重试'),
            ),
          ],
        ),
      ),
    );
  }
}

class _UpcomingCard extends StatelessWidget {
  const _UpcomingCard({
    required this.name,
    this.avatarUrl,
    required this.daysLeft,
    required this.date,
  });

  final String name;
  final String? avatarUrl;
  final int daysLeft;
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final isToday = daysLeft == 0;

    return Container(
      decoration: BoxDecoration(
        gradient: isToday ? AppColors.gradientBirthday : null,
        color: isToday ? null : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppColors.shadowCard,
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          UserAvatar(name: name, avatarUrl: avatarUrl, size: 52, showBorder: isToday),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: AppTextStyles.titleMedium.copyWith(
                    color: isToday ? Colors.white : null,
                  ),
                ),
                Text(
                  DateFormat('MM月dd日').format(date),
                  style: AppTextStyles.bodySmall.copyWith(
                    color: isToday ? Colors.white.withOpacity(0.85) : null,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: isToday
                  ? Colors.white.withOpacity(0.25)
                  : AppColors.birthdayContainer,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              isToday ? '今天 🎂' : '还有 $daysLeft 天',
              style: AppTextStyles.labelMedium.copyWith(
                color: isToday ? Colors.white : AppColors.birthday,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WishSheet extends ConsumerStatefulWidget {
  const _WishSheet({required this.userId, required this.name});
  final int userId;
  final String name;

  @override
  ConsumerState<_WishSheet> createState() => _WishSheetState();
}

class _WishSheetState extends ConsumerState<_WishSheet> {
  final _controller = TextEditingController();
  bool _isAnonymous = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: 24 + MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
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
          Text(
            '送祝福给 ${widget.name} 🎉',
            style: AppTextStyles.headlineSmall,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: '写下你的祝福…',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
            autofocus: true,
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () => setState(() => _isAnonymous = !_isAnonymous),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: _isAnonymous ? AppColors.birthday : Colors.transparent,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: _isAnonymous ? AppColors.birthday : AppColors.outline,
                    ),
                  ),
                  child: _isAnonymous
                      ? const Icon(Icons.check_rounded, size: 14, color: Colors.white)
                      : null,
                ),
                const SizedBox(width: 8),
                const Text('匿名祝福'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _isLoading ? null : _sendWish,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.birthday,
              minimumSize: const Size(double.infinity, 52),
            ),
            child: _isLoading
                ? const SizedBox(
                    width: 20, height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(Colors.white)),
                  )
                : const Text('送出祝福'),
          ),
        ],
      ),
    );
  }

  Future<void> _sendWish() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() => _isLoading = true);
    try {
      await ref.read(apiServiceProvider).sendBirthdayWish(
        widget.userId,
        text,
        isAnonymous: _isAnonymous,
      );
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('祝福已送出 🎉'), backgroundColor: AppColors.birthday),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('发送失败，请稍后再试'), backgroundColor: Colors.red.shade600),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
