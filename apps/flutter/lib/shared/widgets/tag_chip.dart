import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class TagChip extends StatelessWidget {
  const TagChip({
    super.key,
    required this.label,
    this.color,
    this.backgroundColor,
    this.onTap,
    this.isSelected = false,
    this.small = false,
  });

  final String label;
  final Color? color;
  final Color? backgroundColor;
  final VoidCallback? onTap;
  final bool isSelected;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final fgColor = color ?? (isSelected ? AppColors.primary : AppColors.textSecondary);
    final bgColor = backgroundColor ??
        (isSelected ? AppColors.primaryContainer : AppColors.surfaceVariant);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: EdgeInsets.symmetric(
          horizontal: small ? 8 : 12,
          vertical: small ? 3 : 6,
        ),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(20),
          border: isSelected
              ? Border.all(color: AppColors.primary.withOpacity(0.3))
              : null,
        ),
        child: Text(
          label,
          style: (small ? AppTextStyles.caption : AppTextStyles.labelMedium)
              .copyWith(color: fgColor, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}

class TagList extends StatelessWidget {
  const TagList({
    super.key,
    required this.tags,
    this.selectedTag,
    this.onTagSelected,
    this.showAll = false,
  });

  final List<String> tags;
  final String? selectedTag;
  final ValueChanged<String>? onTagSelected;
  final bool showAll;

  @override
  Widget build(BuildContext context) {
    final displayTags = showAll ? tags : tags.take(5).toList();
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final tag in displayTags)
          TagChip(
            label: tag,
            isSelected: selectedTag == tag,
            onTap: onTagSelected != null ? () => onTagSelected!(tag) : null,
          ),
        if (!showAll && tags.length > 5)
          TagChip(
            label: '+${tags.length - 5}',
            color: AppColors.textTertiary,
          ),
      ],
    );
  }
}
