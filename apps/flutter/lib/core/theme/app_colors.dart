import 'package:flutter/material.dart';

/// 英才回响 Design System — Color Tokens
abstract final class AppColors {
  // ── Brand ──────────────────────────────────────────────────────────────
  /// 主色调：深靛蓝，沉稳智慧
  static const primary = Color(0xFF4B5EFC);
  static const primaryLight = Color(0xFF7B8FFF);
  static const primaryDark = Color(0xFF2D3DD4);
  static const primaryContainer = Color(0xFFE8EAFF);
  static const onPrimary = Colors.white;
  static const onPrimaryContainer = Color(0xFF1A237E);

  /// 副色：暖橙，活力温情
  static const secondary = Color(0xFFFF6B35);
  static const secondaryLight = Color(0xFFFF9E70);
  static const secondaryDark = Color(0xFFD44D1A);
  static const secondaryContainer = Color(0xFFFFEDE5);
  static const onSecondary = Colors.white;

  /// 强调色：薄荷绿，新鲜互动
  static const tertiary = Color(0xFF00C9A7);
  static const tertiaryContainer = Color(0xFFDEFFF9);

  // ── Neutral ────────────────────────────────────────────────────────────
  static const background = Color(0xFFF5F7FF);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceVariant = Color(0xFFF0F2FF);
  static const outline = Color(0xFFE2E5F5);
  static const outlineVariant = Color(0xFFEEF0FC);

  // ── Text ───────────────────────────────────────────────────────────────
  static const textPrimary = Color(0xFF1A1D3A);
  static const textSecondary = Color(0xFF6B7280);
  static const textTertiary = Color(0xFFADB5BD);
  static const textDisabled = Color(0xFFCDD3E0);
  static const textOnDark = Colors.white;

  // ── Semantic ───────────────────────────────────────────────────────────
  static const success = Color(0xFF22C55E);
  static const successContainer = Color(0xFFDCFCE7);
  static const warning = Color(0xFFF59E0B);
  static const warningContainer = Color(0xFFFEF3C7);
  static const error = Color(0xFFEF4444);
  static const errorContainer = Color(0xFFFEE2E2);
  static const info = Color(0xFF3B82F6);
  static const infoContainer = Color(0xFFEFF6FF);

  // ── Feature Colors ─────────────────────────────────────────────────────
  /// 生日墙：玫瑰粉
  static const birthday = Color(0xFFFF6B9D);
  static const birthdayContainer = Color(0xFFFFE4EF);

  /// 树洞：深紫，神秘私密
  static const treeHole = Color(0xFF7C3AED);
  static const treeHoleContainer = Color(0xFFF3E8FF);

  /// 活动广场：活力橙
  static const activity = Color(0xFFFF8C00);
  static const activityContainer = Color(0xFFFFF3DC);

  /// 班级日志：藏青
  static const diary = Color(0xFF0EA5E9);
  static const diaryContainer = Color(0xFFE0F5FF);

  /// 讨论区：草绿
  static const discussion = Color(0xFF10B981);
  static const discussionContainer = Color(0xFFD1FAE5);

  /// 班级文化：金黄
  static const culture = Color(0xFFF59E0B);
  static const cultureContainer = Color(0xFFFEF9C3);

  // ── Gradients ──────────────────────────────────────────────────────────
  static const gradientPrimary = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF4B5EFC), Color(0xFF7B4FEB)],
  );

  static const gradientWarm = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF6B35), Color(0xFFFF8C00)],
  );

  static const gradientBirthday = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF6B9D), Color(0xFFFF9A3C)],
  );

  static const gradientTreeHole = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF7C3AED), Color(0xFF4B5EFC)],
  );

  static const gradientSky = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF4B5EFC), Color(0xFF0EA5E9)],
  );

  static const gradientMint = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF00C9A7), Color(0xFF10B981)],
  );

  // ── Shadows ────────────────────────────────────────────────────────────
  static List<BoxShadow> get shadowSmall => [
    BoxShadow(
      color: primary.withOpacity(0.08),
      blurRadius: 8,
      offset: const Offset(0, 2),
    ),
  ];

  static List<BoxShadow> get shadowMedium => [
    BoxShadow(
      color: primary.withOpacity(0.12),
      blurRadius: 16,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> get shadowLarge => [
    BoxShadow(
      color: primary.withOpacity(0.16),
      blurRadius: 32,
      offset: const Offset(0, 8),
    ),
  ];

  static List<BoxShadow> get shadowCard => [
    BoxShadow(
      color: const Color(0xFF1A1D3A).withOpacity(0.06),
      blurRadius: 20,
      offset: const Offset(0, 4),
    ),
    BoxShadow(
      color: const Color(0xFF1A1D3A).withOpacity(0.03),
      blurRadius: 6,
      offset: const Offset(0, 1),
    ),
  ];
}
