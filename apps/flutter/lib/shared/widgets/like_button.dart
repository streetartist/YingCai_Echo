import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class LikeButton extends StatefulWidget {
  const LikeButton({
    super.key,
    required this.count,
    required this.isLiked,
    required this.onToggle,
    this.size = 18,
    this.compact = false,
  });

  final int count;
  final bool isLiked;
  final Future<void> Function() onToggle;
  final double size;
  final bool compact;

  @override
  State<LikeButton> createState() => _LikeButtonState();
}

class _LikeButtonState extends State<LikeButton> {
  bool _isAnimating = false;
  late bool _isLiked;
  late int _count;

  @override
  void initState() {
    super.initState();
    _isLiked = widget.isLiked;
    _count = widget.count;
  }

  @override
  void didUpdateWidget(LikeButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_isAnimating) {
      _isLiked = widget.isLiked;
      _count = widget.count;
    }
  }

  Future<void> _toggle() async {
    if (_isAnimating) return;
    setState(() {
      _isAnimating = true;
      _isLiked = !_isLiked;
      _count += _isLiked ? 1 : -1;
    });
    try {
      await widget.onToggle();
    } catch (_) {
      // Revert on failure
      setState(() {
        _isLiked = !_isLiked;
        _count += _isLiked ? 1 : -1;
      });
    } finally {
      if (mounted) setState(() => _isAnimating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _toggle,
      behavior: HitTestBehavior.opaque,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            switchInCurve: Curves.elasticOut,
            transitionBuilder: (child, animation) => ScaleTransition(
              scale: animation,
              child: child,
            ),
            child: Icon(
              _isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              key: ValueKey(_isLiked),
              color: _isLiked ? AppColors.error : AppColors.textTertiary,
              size: widget.size,
            ),
          ),
          const SizedBox(width: 4),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Text(
              '$_count',
              key: ValueKey(_count),
              style: (widget.compact
                      ? AppTextStyles.labelSmall
                      : AppTextStyles.labelMedium)
                  .copyWith(
                color: _isLiked ? AppColors.error : AppColors.textTertiary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CommentButton extends StatelessWidget {
  const CommentButton({
    super.key,
    required this.count,
    required this.onTap,
    this.size = 18,
  });

  final int count;
  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.chat_bubble_outline_rounded,
            color: AppColors.textTertiary,
            size: size,
          ),
          const SizedBox(width: 4),
          Text(
            '$count',
            style: AppTextStyles.labelMedium.copyWith(
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ),
    );
  }
}
