import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/network/api_service.dart';
import '../../../shared/models/content.dart';
import '../../../shared/providers/tree_hole_provider.dart';
import '../../../shared/widgets/like_button.dart';
import '../../../shared/widgets/empty_state.dart';

class TreeHoleScreen extends ConsumerStatefulWidget {
  const TreeHoleScreen({super.key});

  @override
  ConsumerState<TreeHoleScreen> createState() => _TreeHoleScreenState();
}

class _TreeHoleScreenState extends ConsumerState<TreeHoleScreen> {
  int _page = 1;

  @override
  Widget build(BuildContext context) {
    final postsAsync = ref.watch(treeHoleProvider(_page));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          _TreeHoleAppBar(),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 36, 20, 8),
            sliver: postsAsync.when(
              data: (paged) {
                if (paged.items.isEmpty) {
                  return const SliverToBoxAdapter(
                    child: EmptyState(
                      icon: Icons.forest_rounded,
                      title: '树洞空空如也',
                      description: '来说说心里话吧',
                    ),
                  );
                }
                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, i) => _TreeHoleCard(
                      post: paged.items[i],
                      onReportDone: () => ref.invalidate(treeHoleProvider(_page)),
                    )
                        .animate()
                        .fadeIn(delay: Duration(milliseconds: 60 * i))
                        .slideY(begin: 0.05, delay: Duration(milliseconds: 60 * i)),
                    childCount: paged.items.length,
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
                        Text('加载失败', style: AppTextStyles.bodyMedium),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: () => ref.invalidate(treeHoleProvider(_page)),
                          child: const Text('重试'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showWriteSheet(context),
        icon: const Icon(Icons.edit_rounded),
        label: const Text('说出心里话'),
        backgroundColor: AppColors.treeHole,
      ),
    );
  }

  void _showWriteSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _WriteTreeHoleSheet(
        onPosted: () => ref.invalidate(treeHoleProvider(_page)),
      ),
    );
  }
}

class _TreeHoleAppBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 180,
      pinned: true,
      backgroundColor: AppColors.treeHole,
      leading: Padding(
        padding: const EdgeInsets.all(8),
        child: CircleAvatar(
          backgroundColor: Colors.white.withOpacity(0.2),
          child: IconButton(
            icon: const Icon(Icons.arrow_back_ios_rounded, size: 18),
            color: Colors.white,
            onPressed: () => Navigator.pop(context),
          ),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(gradient: AppColors.gradientTreeHole),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 60, 20, 36),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Row(
                    children: [
                      const Text('🌳', style: TextStyle(fontSize: 36)),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '树洞',
                            style: AppTextStyles.headlineLarge.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            '说出心里话，我们都在听',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: Colors.white.withOpacity(0.85),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.shield_rounded, size: 14, color: Colors.white),
                        const SizedBox(width: 6),
                        Text(
                          '默认匿名 · 内容经过审核',
                          style: AppTextStyles.caption.copyWith(color: Colors.white),
                        ),
                      ],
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

class _TreeHoleCard extends ConsumerWidget {
  const _TreeHoleCard({required this.post, required this.onReportDone});
  final TreeHolePost post;
  final VoidCallback onReportDone;

  static const _colors = [
    Color(0xFFF5F0FF),
    Color(0xFFFFF0F5),
    Color(0xFFF0F5FF),
    Color(0xFFFFF8F0),
    Color(0xFFF0FFF5),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bgColor = _colors[post.id % _colors.length];

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.treeHole.withOpacity(0.08),
        ),
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Author
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  gradient: post.isAnonymous
                      ? AppColors.gradientTreeHole
                      : AppColors.gradientPrimary,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    post.isAnonymous ? '匿' : (post.authorName?[0] ?? '?'),
                    style: AppTextStyles.titleMedium.copyWith(
                      color: Colors.white,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      post.isAnonymous ? '匿名用户' : (post.authorName ?? '匿名'),
                      style: AppTextStyles.titleMedium,
                    ),
                    Text(
                      _formatTime(post.createdAt),
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              if (post.isAnonymous)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.treeHoleContainer,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    '匿名',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.treeHole,
                    ),
                  ),
                ),
              const SizedBox(width: 4),
              if (post.isOwner)
                GestureDetector(
                  onTap: () => _showDeleteDialog(context, ref),
                  child: const Icon(
                    Icons.delete_outline_rounded,
                    size: 16,
                    color: AppColors.textTertiary,
                  ),
                )
              else
                GestureDetector(
                  onTap: () => _showReportDialog(context, ref),
                  child: const Icon(
                    Icons.flag_outlined,
                    size: 16,
                    color: AppColors.textTertiary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          // Content
          Text(post.content, style: AppTextStyles.bodyMedium),
          const SizedBox(height: 14),
          // Actions
          Row(
            children: [
              LikeButton(
                count: post.likeCount,
                isLiked: post.isLiked,
                onToggle: () => post.isLiked
                    ? ref.read(apiServiceProvider).unlike('TREE_HOLE', post.id)
                    : ref.read(apiServiceProvider).like('TREE_HOLE', post.id),
              ),
              const SizedBox(width: 16),
              CommentButton(
                count: post.commentCount,
                onTap: () {},
              ),
              const Spacer(),
              GestureDetector(
                onTap: () {},
                child: Icon(
                  Icons.share_outlined,
                  size: 16,
                  color: AppColors.textTertiary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('删除树洞'),
        content: const Text('确认删除这条树洞？删除后无法恢复。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await ref.read(apiServiceProvider).deleteTreeHolePost(post.id);
                onReportDone();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('已删除')),
                  );
                }
              } catch (_) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('删除失败，请稍后再试')),
                  );
                }
              }
            },
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }

  void _showReportDialog(BuildContext context, WidgetRef ref) {
    String? selectedReason;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('举报内容'),
        content: StatefulBuilder(
          builder: (ctx2, setSt) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final reason in ['SPAM', 'INAPPROPRIATE', 'HARASSMENT', 'OTHER'])
                RadioListTile<String>(
                  title: Text(_reasonLabel(reason)),
                  value: reason,
                  groupValue: selectedReason,
                  onChanged: (v) => setSt(() => selectedReason = v),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: selectedReason == null
                ? null
                : () async {
                    Navigator.pop(ctx);
                    try {
                      await ref.read(apiServiceProvider).createReport(
                        targetType: 'TREE_HOLE',
                        targetId: post.id,
                        reason: selectedReason!,
                      );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('举报已提交，感谢反馈')),
                        );
                      }
                      onReportDone();
                    } catch (_) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('举报失败，请稍后再试')),
                        );
                      }
                    }
                  },
            child: const Text('提交'),
          ),
        ],
      ),
    );
  }

  String _reasonLabel(String reason) {
    switch (reason) {
      case 'SPAM': return '垃圾/广告';
      case 'INAPPROPRIATE': return '不适当内容';
      case 'HARASSMENT': return '骚扰/霸凌';
      default: return '其他';
    }
  }

  String _formatTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}分钟前';
    if (diff.inHours < 24) return '${diff.inHours}小时前';
    return DateFormat('MM-dd HH:mm').format(dt);
  }
}

class _WriteTreeHoleSheet extends ConsumerStatefulWidget {
  const _WriteTreeHoleSheet({required this.onPosted});
  final VoidCallback onPosted;

  @override
  ConsumerState<_WriteTreeHoleSheet> createState() => _WriteTreeHoleSheetState();
}

class _WriteTreeHoleSheetState extends ConsumerState<_WriteTreeHoleSheet> {
  final _controller = TextEditingController();
  bool _isAnonymous = true;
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
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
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
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: AppColors.gradientTreeHole,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.edit_rounded, color: Colors.white, size: 18),
                ),
                const SizedBox(width: 12),
                Text('向树洞说…', style: AppTextStyles.headlineSmall),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _controller,
              maxLines: 6,
              minLines: 4,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: '说出你的心里话，这里没有评判，只有陪伴…',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: AppColors.treeHoleContainer.withOpacity(0.5),
              ),
              autofocus: true,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                GestureDetector(
                  onTap: () => setState(() => _isAnonymous = !_isAnonymous),
                  child: Row(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: _isAnonymous ? AppColors.treeHole : Colors.transparent,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: _isAnonymous
                                ? AppColors.treeHole
                                : AppColors.outline,
                          ),
                        ),
                        child: _isAnonymous
                            ? const Icon(Icons.check_rounded,
                                size: 14, color: Colors.white)
                            : null,
                      ),
                      const SizedBox(width: 8),
                      Text('匿名发布', style: AppTextStyles.bodyMedium),
                    ],
                  ),
                ),
                const Spacer(),
                Text(
                  '${_controller.text.length}/500',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _isLoading ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.treeHole,
                minimumSize: const Size(double.infinity, 52),
              ),
              child: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation(Colors.white),
                      ),
                    )
                  : const Text('放进树洞'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() => _isLoading = true);
    try {
      await ref.read(apiServiceProvider).createTreeHolePost(text, isAnonymous: _isAnonymous);
      if (mounted) {
        Navigator.pop(context);
        widget.onPosted();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('发布失败：${e.toString().contains('审核') ? '内容待审核' : '请稍后再试'}'),
            backgroundColor: Colors.red.shade600,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
