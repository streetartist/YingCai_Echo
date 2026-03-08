import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../models/content.dart';

class ContentStatusBadge extends StatelessWidget {
  const ContentStatusBadge({super.key, required this.status});
  final ContentStatus status;

  @override
  Widget build(BuildContext context) {
    final (color, bg, label) = switch (status) {
      ContentStatus.published => (AppColors.success, AppColors.successContainer, '已发布'),
      ContentStatus.pendingReview => (AppColors.warning, AppColors.warningContainer, '审核中'),
      ContentStatus.rejected => (AppColors.error, AppColors.errorContainer, '已拒绝'),
      ContentStatus.draft => (AppColors.textSecondary, AppColors.surfaceVariant, '草稿'),
      ContentStatus.archived => (AppColors.textTertiary, AppColors.surfaceVariant, '已归档'),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: AppTextStyles.caption.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
