import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/network/api_service.dart';
import '../../../shared/models/content.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../shared/providers/discussion_provider.dart';
import '../../../shared/widgets/user_avatar.dart';
import '../../../shared/widgets/like_button.dart';
import '../../../shared/widgets/tag_chip.dart';
import '../../../shared/widgets/empty_state.dart';

class DiscussionScreen extends ConsumerStatefulWidget {
  const DiscussionScreen({super.key});

  @override
  ConsumerState<DiscussionScreen> createState() => _DiscussionScreenState();
}

class _DiscussionScreenState extends ConsumerState<DiscussionScreen> {
  String? _selectedTag;

  static const _allTags = ['全部', '学习', '生活', '求助', '吐槽', '分享', '娱乐', '感悟'];

  // Record 有结构相等性：(1, null) == (1, null) → Riverpod 复用同一 Provider，无死循环
  DiscussionParams get _params => (1, _selectedTag);

  @override
  Widget build(BuildContext context) {
    final discussionsAsync = ref.watch(discussionsProvider(_params));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          _DiscussionAppBar(),
          // Tags filter
          SliverToBoxAdapter(
            child: SizedBox(
              height: 50,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                itemCount: _allTags.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) => TagChip(
                  label: _allTags[i],
                  isSelected: (_selectedTag ?? '全部') == _allTags[i],
                  onTap: () => setState(
                    () => _selectedTag = _allTags[i] == '全部' ? null : _allTags[i],
                  ),
                ),
              ),
            ),
          ),
          discussionsAsync.when(
            data: (paged) {
              if (paged.items.isEmpty) {
                return const SliverToBoxAdapter(
                  child: EmptyState(
                    icon: Icons.chat_bubble_outline_rounded,
                    title: '还没有讨论',
                    description: '来发起第一个话题吧',
                  ),
                );
              }
              return SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, i) => _DiscussionCard(
                          discussion: paged.items[i],
                          onDeleted: () => ref.invalidate(discussionsProvider(_params)),
                        )
                        .animate()
                        .fadeIn(delay: Duration(milliseconds: 50 * i))
                        .slideY(begin: 0.05, delay: Duration(milliseconds: 50 * i)),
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
                        onPressed: () => ref.invalidate(discussionsProvider(_params)),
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
        label: const Text('发起讨论'),
        backgroundColor: AppColors.discussion,
      ),
    );
  }

  void _showCreateSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CreateDiscussionSheet(
        onCreated: () => ref.invalidate(discussionsProvider(_params)),
      ),
    );
  }
}

class _DiscussionAppBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 150,
      pinned: true,
      backgroundColor: AppColors.discussion,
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
          decoration: const BoxDecoration(gradient: AppColors.gradientMint),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    '💬 讨论区',
                    style: AppTextStyles.headlineLarge.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    '提问、分享、交流',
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

class _DiscussionCard extends ConsumerWidget {
  const _DiscussionCard({required this.discussion, required this.onDeleted});
  final Discussion discussion;
  final VoidCallback onDeleted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider);
    final isOwner = currentUser != null && discussion.author.id == currentUser.id;

    return GestureDetector(
      onTap: () => context.push('/discussion/${discussion.id}'),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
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
                UserAvatar(
                  name: discussion.author.nickname,
                  avatarUrl: discussion.author.avatarUrl,
                  size: 32,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    discussion.author.nickname,
                    style: AppTextStyles.titleSmall.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Text(
                  _formatTime(discussion.createdAt),
                  style: AppTextStyles.caption,
                ),
                if (isOwner) ...[
                  const SizedBox(width: 4),
                  GestureDetector(
                    onTap: () => _showDeleteDialog(context, ref),
                    child: const Icon(Icons.delete_outline_rounded,
                        size: 16, color: AppColors.textTertiary),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 10),
            Text(discussion.title, style: AppTextStyles.titleMedium),
            const SizedBox(height: 6),
            Text(
              discussion.content,
              style: AppTextStyles.bodySmall,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                ...discussion.tags.map((t) => Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: TagChip(label: t, small: true, color: AppColors.discussion),
                )),
                const Spacer(),
                LikeButton(
                  count: discussion.likeCount,
                  isLiked: discussion.isLiked,
                  onToggle: () => discussion.isLiked
                      ? ref.read(apiServiceProvider).unlike('DISCUSSION', discussion.id)
                      : ref.read(apiServiceProvider).like('DISCUSSION', discussion.id),
                  compact: true,
                ),
                const SizedBox(width: 12),
                CommentButton(
                  count: discussion.commentCount,
                  onTap: () => context.push('/discussion/${discussion.id}'),
                  size: 15,
                ),
                const SizedBox(width: 12),
                Row(
                  children: [
                    const Icon(Icons.visibility_outlined, size: 15, color: AppColors.textTertiary),
                    const SizedBox(width: 3),
                    Text(
                      '${discussion.viewCount}',
                      style: AppTextStyles.labelSmall,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('删除讨论'),
        content: const Text('确认删除这条讨论？删除后无法恢复。'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await ref.read(apiServiceProvider).deleteDiscussion(discussion.id);
                onDeleted();
                if (context.mounted) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(const SnackBar(content: Text('已删除')));
                }
              } catch (_) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(const SnackBar(content: Text('删除失败，请稍后再试')));
                }
              }
            },
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return '${diff.inHours}h';
    return DateFormat('MM-dd').format(dt);
  }
}

class _CreateDiscussionSheet extends ConsumerStatefulWidget {
  const _CreateDiscussionSheet({required this.onCreated});
  final VoidCallback onCreated;

  @override
  ConsumerState<_CreateDiscussionSheet> createState() => _CreateDiscussionSheetState();
}

class _CreateDiscussionSheetState extends ConsumerState<_CreateDiscussionSheet> {
  final _titleCtrl = TextEditingController();
  final _contentCtrl = TextEditingController();
  String? _selectedTag;
  bool _isLoading = false;

  static const _tags = ['学习', '生活', '求助', '吐槽', '分享', '娱乐', '感悟'];

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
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
                  width: 36, height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.outline,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text('发起讨论', style: AppTextStyles.headlineSmall),
              const SizedBox(height: 20),
              Text('标题', style: AppTextStyles.titleMedium),
              const SizedBox(height: 8),
              TextField(
                controller: _titleCtrl,
                decoration: const InputDecoration(hintText: '简短概括你的问题或话题'),
              ),
              const SizedBox(height: 16),
              Text('内容', style: AppTextStyles.titleMedium),
              const SizedBox(height: 8),
              TextField(
                controller: _contentCtrl,
                maxLines: 4,
                decoration: const InputDecoration(hintText: '详细描述一下…'),
              ),
              const SizedBox(height: 16),
              Text('标签', style: AppTextStyles.titleMedium),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: _tags.map((t) {
                  final isSel = _selectedTag == t;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedTag = isSel ? null : t),
                    child: TagChip(label: t, isSelected: isSel, color: AppColors.discussion),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.discussion,
                  minimumSize: const Size(double.infinity, 52),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 20, height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(Colors.white)),
                      )
                    : const Text('发布'),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _submit() async {
    final title = _titleCtrl.text.trim();
    final content = _contentCtrl.text.trim();
    if (title.isEmpty || content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请填写标题和内容')),
      );
      return;
    }
    setState(() => _isLoading = true);
    try {
      await ref.read(apiServiceProvider).createDiscussion(
        title,
        content,
        tags: _selectedTag != null ? [_selectedTag!] : [],
      );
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
