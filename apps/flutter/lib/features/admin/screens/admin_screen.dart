import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/models/user.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../shared/providers/admin_provider.dart';
import '../../../shared/widgets/gradient_card.dart';
import '../../../shared/widgets/user_avatar.dart';
import '../../../core/network/api_service.dart';

class AdminScreen extends ConsumerStatefulWidget {
  const AdminScreen({super.key});

  @override
  ConsumerState<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends ConsumerState<AdminScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    final role = ref.read(currentRoleProvider);
    final tabCount = role == UserRole.superAdmin ? 5 : role.canManageUsers ? 4 : 3;
    _tabController = TabController(length: tabCount, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final role = ref.watch(currentRoleProvider);
    final tabCount = role == UserRole.superAdmin ? 5 : role.canManageUsers ? 4 : 3;
    final tabs = [
      const Tab(text: '待审核'),
      const Tab(text: '举报'),
      const Tab(text: '审核日志'),
      if (role.canManageUsers) const Tab(text: '用户管理'),
      if (role == UserRole.superAdmin) const Tab(text: '系统设置'),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          SliverAppBar(
            expandedHeight: 160,
            pinned: true,
            backgroundColor: AppColors.treeHole,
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
                decoration: const BoxDecoration(gradient: AppColors.gradientTreeHole),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 60, 20, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          '管理面板',
                          style: AppTextStyles.headlineLarge.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '权限：${role.displayName}',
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
              preferredSize: const Size.fromHeight(52),
              child: Container(
                decoration: const BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: TabBar(
                  controller: _tabController,
                  isScrollable: tabCount > 4,
                  tabAlignment: tabCount > 4 ? TabAlignment.start : TabAlignment.fill,
                  tabs: tabs,
                  indicatorColor: AppColors.treeHole,
                  labelColor: AppColors.treeHole,
                  unselectedLabelColor: AppColors.textSecondary,
                ),
              ),
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabController,
          children: [
            _PendingReviewTab(),
            _ReportsTab(),
            _AuditLogTab(),
            if (role.canManageUsers) _UserManagementTab(),
            if (role == UserRole.superAdmin) _SystemConfigTab(),
          ],
        ),
      ),
    );
  }
}

// ── Pending Review Tab ────────────────────────────────────────────────────────

class _PendingReviewTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(pendingSummaryProvider);

    return summaryAsync.when(
      data: (summary) {
        final total = summary['total'] as int? ?? 0;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _SummaryCard(
              items: [
                ('日志主题', summary['diaries'] as int? ?? 0),
                ('楼层', summary['floors'] as int? ?? 0),
                ('树洞', summary['treeHoles'] as int? ?? 0),
                ('讨论', summary['discussions'] as int? ?? 0),
              ],
              total: total,
            ),
            const SizedBox(height: 16),
            if (total == 0)
              const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(height: 40),
                    Icon(Icons.check_circle_outline_rounded, size: 64, color: AppColors.success),
                    SizedBox(height: 12),
                    Text('没有待审核内容', style: AppTextStyles.headlineSmall),
                  ],
                ),
              )
            else
              Text(
                '共 $total 条待审核，请前往各内容页面处理',
                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('加载失败，请重试')),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.items, required this.total});
  final List<(String, int)> items;
  final int total;

  @override
  Widget build(BuildContext context) {
    return GradientCard(
      gradient: AppColors.gradientPrimary,
      borderRadius: 16,
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: items.map((item) => Column(
              children: [
                Text(
                  item.$2.toString(),
                  style: AppTextStyles.headlineMedium.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(item.$1, style: AppTextStyles.caption.copyWith(color: Colors.white.withOpacity(0.8))),
              ],
            )).toList(),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '共 $total 条待处理',
              style: AppTextStyles.labelMedium.copyWith(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Reports Tab ───────────────────────────────────────────────────────────────

class _ReportsTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reportsAsync = ref.watch(reportsProvider('PENDING'));

    return reportsAsync.when(
      data: (data) {
        final items = data['items'] as List<Map<String, dynamic>>;
        if (items.isEmpty) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_circle_outline_rounded, size: 64, color: AppColors.success),
                SizedBox(height: 12),
                Text('暂无待处理举报', style: AppTextStyles.headlineSmall),
              ],
            ),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (_, i) => _ReportCard(report: items[i])
              .animate().fadeIn(delay: Duration(milliseconds: 60 * i)),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => const Center(child: Text('加载失败')),
    );
  }
}

class _ReportCard extends ConsumerWidget {
  const _ReportCard({required this.report});
  final Map<String, dynamic> report;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.warningContainer,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(report['targetType'] as String? ?? '', style: AppTextStyles.caption.copyWith(color: AppColors.warning)),
              ),
              const SizedBox(width: 8),
              Text(report['reason'] as String? ?? '', style: AppTextStyles.labelMedium.copyWith(fontWeight: FontWeight.bold)),
            ],
          ),
          if (report['description'] != null) ...[
            const SizedBox(height: 8),
            Text(report['description'] as String, style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
          ],
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton(
                onPressed: () => _dismiss(context, ref, report['id'] as int),
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 36)),
                child: const Text('忽略'),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () => _resolve(context, ref, report['id'] as int),
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.error, minimumSize: const Size(0, 36)),
                child: const Text('删除内容'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _resolve(BuildContext context, WidgetRef ref, int id) async {
    await ref.read(apiServiceProvider).resolveReport(id, deleteContent: true);
    ref.invalidate(reportsProvider);
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('已删除举报内容')));
  }

  Future<void> _dismiss(BuildContext context, WidgetRef ref, int id) async {
    await ref.read(apiServiceProvider).dismissReport(id);
    ref.invalidate(reportsProvider);
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('已忽略举报')));
  }
}

// ── Audit Log Tab ─────────────────────────────────────────────────────────────

class _AuditLogTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logsAsync = ref.watch(
      FutureProvider.autoDispose((ref) => ref.read(apiServiceProvider).getAuditLogs()),
    );

    return logsAsync.when(
      data: (data) {
        if (data.items.isEmpty) {
          return const Center(child: Text('暂无审核记录'));
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: data.items.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (_, i) {
            final log = data.items[i];
            final action = log['action'] as String? ?? '';
            final isApprove = action.contains('APPROVE');
            final isReject = action.contains('REJECT');
            final color = isApprove ? AppColors.success : isReject ? AppColors.error : AppColors.warning;
            final operator = log['operator'] as Map<String, dynamic>?;

            return Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                boxShadow: AppColors.shadowCard,
              ),
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 36, height: 36,
                    decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                    child: Icon(
                      isApprove ? Icons.check_rounded : isReject ? Icons.close_rounded : Icons.visibility_rounded,
                      size: 18, color: color,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(action, style: AppTextStyles.titleSmall),
                        Text(
                          '${log['targetType']} #${log['targetId']} · ${operator?['nickname'] ?? ''}',
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(delay: Duration(milliseconds: 40 * i));
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => const Center(child: Text('加载失败')),
    );
  }
}

// ── User Management Tab ───────────────────────────────────────────────────────

class _UserManagementTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(adminStatsProvider);
    final usersAsync = ref.watch(usersListProvider(1));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        statsAsync.when(
          data: (stats) {
            final users = stats['users'] as Map<String, dynamic>? ?? {};
            return GradientCard(
              gradient: AppColors.gradientPrimary,
              borderRadius: 16,
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _AdminStat(value: '${users['total'] ?? 0}', label: '总成员'),
                  Container(width: 1, height: 36, color: Colors.white.withOpacity(0.3)),
                  _AdminStat(value: '${users['pending'] ?? 0}', label: '待审批'),
                  Container(width: 1, height: 36, color: Colors.white.withOpacity(0.3)),
                  _AdminStat(value: '${(users['total'] ?? 0) - (users['approved'] ?? 0)}', label: '其他'),
                ],
              ),
            );
          },
          loading: () => const SizedBox(height: 80, child: Center(child: CircularProgressIndicator())),
          error: (_, __) => const SizedBox.shrink(),
        ),
        const SizedBox(height: 16),
        usersAsync.when(
          data: (data) {
            final items = data['items'] as List<Map<String, dynamic>>;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('所有成员', style: AppTextStyles.headlineSmall),
                const SizedBox(height: 12),
                ...items.map((user) => _UserTile(user: user)),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => const Text('加载失败'),
        ),
      ],
    );
  }
}

class _UserTile extends ConsumerWidget {
  const _UserTile({required this.user});
  final Map<String, dynamic> user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final approvalStatus = user['approvalStatus'] as String? ?? 'PENDING';
    final isActive = user['isActive'] as bool? ?? true;
    final role = user['role'] as String? ?? 'MEMBER';
    final nickname = user['nickname'] as String? ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        boxShadow: AppColors.shadowCard,
      ),
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          UserAvatar(name: nickname, size: 44),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(nickname, style: AppTextStyles.titleMedium),
                Text('$role · ${approvalStatus == 'PENDING' ? '待审批' : isActive ? '正常' : '封禁'}', style: AppTextStyles.caption),
              ],
            ),
          ),
          if (approvalStatus == 'PENDING') ...[
            OutlinedButton(
              onPressed: () => _action(context, ref, 'reject'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: const BorderSide(color: AppColors.error),
                minimumSize: const Size(0, 34),
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
              child: const Text('拒绝'),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () => _action(context, ref, 'approve'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.success,
                minimumSize: const Size(0, 34),
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
              child: const Text('批准'),
            ),
          ] else
            PopupMenuButton<String>(
              onSelected: (a) => _action(context, ref, a),
              itemBuilder: (ctx) {
                final currentRole = ref.read(currentRoleProvider);
                return [
                  if (isActive)
                    const PopupMenuItem(value: 'ban', child: Text('封禁'))
                  else
                    const PopupMenuItem(value: 'unban', child: Text('解封')),
                  if (currentRole == UserRole.superAdmin)
                    const PopupMenuItem(value: 'setRole', child: Text('设置角色')),
                ];
              },
            ),
        ],
      ),
    );
  }

  Future<void> _action(BuildContext context, WidgetRef ref, String action) async {
    final api = ref.read(apiServiceProvider);
    final id = user['id'] as int;
    if (action == 'setRole') {
      await _showSetRoleDialog(context, ref, id);
      return;
    }
    switch (action) {
      case 'approve': await api.approveUser(id);
      case 'reject': await api.rejectUser(id);
      case 'ban': await api.banUser(id);
      case 'unban': await api.unbanUser(id);
    }
    ref.invalidate(usersListProvider);
    ref.invalidate(adminStatsProvider);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('操作成功')));
    }
  }

  Future<void> _showSetRoleDialog(BuildContext context, WidgetRef ref, int userId) async {
    String? selectedRole;
    const roles = [
      ('MEMBER', '成员'),
      ('CLASS_OFFICER', '班委'),
      ('ADMIN_L1', '管理员 L1'),
      ('ADMIN_L2', '高级管理员 L2'),
      ('SUPER_ADMIN', '超级管理员'),
    ];

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx2, setSt) => AlertDialog(
          title: const Text('设置用户角色'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: roles.map((r) => RadioListTile<String>(
              title: Text(r.$2),
              value: r.$1,
              groupValue: selectedRole,
              onChanged: (v) => setSt(() => selectedRole = v),
              dense: true,
            )).toList(),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx2, false), child: const Text('取消')),
            FilledButton(
              onPressed: selectedRole == null ? null : () => Navigator.pop(ctx2, true),
              child: const Text('确认'),
            ),
          ],
        ),
      ),
    );

    if (confirmed != true || selectedRole == null || !context.mounted) return;
    try {
      await ref.read(apiServiceProvider).setUserRole(userId, selectedRole!);
      ref.invalidate(usersListProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('角色已更新')));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('设置失败，请稍后再试')));
      }
    }
  }
}

// ── System Config Tab ─────────────────────────────────────────────────────────

class _SystemConfigTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inviteCodesAsync = ref.watch(inviteCodesProvider);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('邀请码管理', style: AppTextStyles.headlineSmall),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: () => _generateCode(context, ref),
          icon: const Icon(Icons.add),
          label: const Text('生成邀请码'),
        ),
        const SizedBox(height: 12),
        inviteCodesAsync.when(
          data: (data) {
            final codes = data['items'] as List<Map<String, dynamic>>;
            return Column(
              children: codes.map((c) => _InviteCodeTile(code: c)).toList(),
            );
          },
          loading: () => const CircularProgressIndicator(),
          error: (_, __) => const Text('加载失败'),
        ),
      ],
    );
  }

  Future<void> _generateCode(BuildContext context, WidgetRef ref) async {
    await ref.read(apiServiceProvider).createInviteCodes(count: 1);
    ref.invalidate(inviteCodesProvider);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('邀请码已生成')));
    }
  }
}

class _InviteCodeTile extends ConsumerWidget {
  const _InviteCodeTile({required this.code});
  final Map<String, dynamic> code;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isActive = code['isActive'] as bool? ?? false;
    final usedBy = code['usedBy'] as Map<String, dynamic>?;

    return ListTile(
      leading: Icon(
        isActive && usedBy == null ? Icons.key_rounded : Icons.key_off_rounded,
        color: isActive && usedBy == null ? Colors.green : Colors.grey,
      ),
      title: Text(
        code['code'] as String? ?? '',
        style: const TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.bold),
      ),
      subtitle: Text(usedBy != null ? '已使用 by ${usedBy['nickname']}' : isActive ? '可用' : '已停用'),
      trailing: isActive && usedBy == null
          ? IconButton(
              icon: const Icon(Icons.block_rounded, color: Colors.red),
              onPressed: () async {
                await ref.read(apiServiceProvider).deactivateInviteCode(code['id'] as int);
                ref.invalidate(inviteCodesProvider);
              },
            )
          : null,
    );
  }
}

// ── Helpers ───────────────────────────────────────────────────────────────────

class _AdminStat extends StatelessWidget {
  const _AdminStat({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: AppTextStyles.headlineMedium.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
        Text(label, style: AppTextStyles.caption.copyWith(color: Colors.white.withOpacity(0.8))),
      ],
    );
  }
}
