import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/providers/auth_provider.dart';

class PendingApprovalScreen extends ConsumerWidget {
  const PendingApprovalScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.gradientPrimary),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 60),
              _buildIllustration(),
              const SizedBox(height: 40),
              _buildContent(context, ref),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIllustration() {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withOpacity(0.4), width: 2),
      ),
      child: const Icon(
        Icons.hourglass_top_rounded,
        size: 56,
        color: Colors.white,
      ),
    )
        .animate(onPlay: (c) => c.repeat())
        .shimmer(delay: 1.seconds, duration: 1.5.seconds, color: Colors.white38)
        .animate()
        .scale(duration: 600.ms, curve: Curves.elasticOut);
  }

  Widget _buildContent(BuildContext context, WidgetRef ref) {
    return Expanded(
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Text(
              '等待审批',
              style: AppTextStyles.headlineLarge,
            )
                .animate()
                .fadeIn(delay: 200.ms)
                .slideY(begin: 0.2),
            const SizedBox(height: 12),
            Text(
              '您的账号正在等待管理员审批。\n审批通过后您将收到通知，届时即可使用全部功能。',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            )
                .animate()
                .fadeIn(delay: 300.ms)
                .slideY(begin: 0.2),
            const SizedBox(height: 32),
            _buildSteps(),
            const Spacer(),
            Column(
              children: [
                OutlinedButton(
                  onPressed: () =>
                      ref.read(authStateNotifierProvider.notifier).refreshUser(),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.refresh_rounded, size: 18),
                      SizedBox(width: 8),
                      Text('刷新审批状态'),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () =>
                      ref.read(authStateNotifierProvider.notifier).logout(),
                  child: Text(
                    '退出登录',
                    style: AppTextStyles.labelMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      )
          .animate()
          .slideY(begin: 1.0, duration: 500.ms, delay: 100.ms, curve: Curves.easeOut),
    );
  }

  Widget _buildSteps() {
    final steps = [
      (Icons.app_registration_rounded, '完成注册', '您已成功提交注册申请', true),
      (Icons.admin_panel_settings_rounded, '等待审批', '管理员正在处理您的申请', false),
      (Icons.celebration_rounded, '加入班级', '审批通过即可使用全部功能', false),
    ];

    return Column(
      children: steps.asMap().entries.map((entry) {
        final (i, (icon, title, desc, done)) = (entry.key, entry.value);
        return _StepItem(
          icon: icon,
          title: title,
          description: desc,
          isDone: done,
          isActive: !done && i == 1,
          showLine: i < steps.length - 1,
        );
      }).toList(),
    );
  }
}

class _StepItem extends StatelessWidget {
  const _StepItem({
    required this.icon,
    required this.title,
    required this.description,
    required this.isDone,
    required this.isActive,
    required this.showLine,
  });

  final IconData icon;
  final String title;
  final String description;
  final bool isDone;
  final bool isActive;
  final bool showLine;

  @override
  Widget build(BuildContext context) {
    final color = isDone
        ? AppColors.success
        : isActive
            ? AppColors.primary
            : AppColors.textTertiary;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isDone
                      ? AppColors.successContainer
                      : isActive
                          ? AppColors.primaryContainer
                          : AppColors.surfaceVariant,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isDone ? Icons.check_rounded : icon,
                  size: 20,
                  color: color,
                ),
              ),
              if (showLine)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    decoration: BoxDecoration(
                      color: isDone
                          ? AppColors.success.withOpacity(0.3)
                          : AppColors.outlineVariant,
                      borderRadius: BorderRadius.circular(1),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.titleMedium.copyWith(color: color),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    description,
                    style: AppTextStyles.bodySmall,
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
