import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.name,
    this.avatarUrl,
    this.size = 40,
    this.showBorder = false,
    this.onTap,
  });

  final String name;
  final String? avatarUrl;
  final double size;
  final bool showBorder;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final initials = name.isNotEmpty ? name[0] : '?';

    Widget avatar = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppColors.gradientPrimary,
        border: showBorder
            ? Border.all(color: Colors.white, width: 2)
            : null,
        boxShadow: showBorder ? AppColors.shadowSmall : null,
      ),
      child: avatarUrl != null
          ? ClipOval(
              child: CachedNetworkImage(
                imageUrl: avatarUrl!,
                fit: BoxFit.cover,
                placeholder: (_, __) => _Initials(initials: initials, size: size),
                errorWidget: (_, __, ___) => _Initials(initials: initials, size: size),
              ),
            )
          : _Initials(initials: initials, size: size),
    );

    if (onTap != null) {
      return GestureDetector(onTap: onTap, child: avatar);
    }
    return avatar;
  }
}

class _Initials extends StatelessWidget {
  const _Initials({required this.initials, required this.size});
  final String initials;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        initials,
        style: AppTextStyles.titleMedium.copyWith(
          color: Colors.white,
          fontSize: size * 0.4,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Stacked avatars (e.g. activity participants)
class StackedAvatars extends StatelessWidget {
  const StackedAvatars({
    super.key,
    required this.users,
    this.size = 28,
    this.maxCount = 4,
    this.extraCount = 0,
  });

  final List<({String name, String? avatarUrl})> users;
  final double size;
  final int maxCount;
  final int extraCount;

  @override
  Widget build(BuildContext context) {
    final visible = users.take(maxCount).toList();
    final extra = extraCount + (users.length > maxCount ? users.length - maxCount : 0);

    return SizedBox(
      height: size,
      width: size + (visible.length - 1) * (size * 0.6) + (extra > 0 ? size * 0.6 : 0),
      child: Stack(
        children: [
          for (var i = 0; i < visible.length; i++)
            Positioned(
              left: i * (size * 0.6),
              child: UserAvatar(
                name: visible[i].name,
                avatarUrl: visible[i].avatarUrl,
                size: size,
                showBorder: true,
              ),
            ),
          if (extra > 0)
            Positioned(
              left: visible.length * (size * 0.6),
              child: Container(
                width: size,
                height: size,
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
                      fontSize: size * 0.3,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
