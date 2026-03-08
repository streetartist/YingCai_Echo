import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/network/api_service.dart';
import '../../../shared/models/content.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../shared/widgets/user_avatar.dart';
import '../../../shared/widgets/like_button.dart';
import '../providers/discussion_detail_provider.dart';

class DiscussionDetailScreen extends ConsumerStatefulWidget {
  const DiscussionDetailScreen({super.key, required this.discussionId});
  final int discussionId;

  @override
  ConsumerState<DiscussionDetailScreen> createState() =>
      _DiscussionDetailScreenState();
}

class _DiscussionDetailScreenState
    extends ConsumerState<DiscussionDetailScreen> {
  final _commentController = TextEditingController();
  final _focusNode = FocusNode();
  int? _replyingToCommentId;
  String? _replyingToName;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _commentController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _startReply(int commentId, String authorName) {
    setState(() {
      _replyingToCommentId = commentId;
      _replyingToName = authorName;
    });
    _focusNode.requestFocus();
  }

  void _cancelReply() {
    setState(() {
      _replyingToCommentId = null;
      _replyingToName = null;
    });
  }

  Future<void> _submitComment() async {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;
    setState(() => _isSubmitting = true);
    try {
      await ref.read(apiServiceProvider).addComment(
            'DISCUSSION',
            widget.discussionId,
            text,
            parentId: _replyingToCommentId,
          );
      if (mounted) {
        _commentController.clear();
        _cancelReply();
        _focusNode.unfocus();
        ref.invalidate(discussionCommentsProvider(widget.discussionId));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('评论已发布')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('评论发布失败，请稍后再试'),
            backgroundColor: Colors.red.shade600,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final discussionAsync =
        ref.watch(discussionDetailProvider(widget.discussionId));

    return discussionAsync.when(
      loading: () => Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.discussion,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.discussion,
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
        ),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline,
                  size: 40, color: AppColors.error),
              const SizedBox(height: 12),
              Text('加载失败', style: AppTextStyles.bodyMedium),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => ref
                    .invalidate(discussionDetailProvider(widget.discussionId)),
                child: const Text('重试'),
              ),
            ],
          ),
        ),
      ),
      data: (discussion) => _buildScaffold(discussion),
    );
  }

  Widget _buildScaffold(Discussion discussion) {
    final commentsAsync =
        ref.watch(discussionCommentsProvider(widget.discussionId));
    final currentUser = ref.watch(currentUserProvider);
    final isOwner =
        currentUser != null && discussion.author.id == currentUser.id;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(discussion, isOwner),
          // Discussion body card
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
              child: _DiscussionBodyCard(discussion: discussion),
            ),
          ),
          // Comments section header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Row(
                children: [
                  const Icon(Icons.chat_bubble_outline_rounded,
                      size: 16, color: AppColors.discussion),
                  const SizedBox(width: 6),
                  Text(
                    '${discussion.commentCount} 条评论',
                    style: AppTextStyles.titleMedium.copyWith(
                      color: AppColors.discussion,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Comments list
          commentsAsync.when(
            loading: () => const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
            error: (e, _) => SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline,
                          size: 32, color: AppColors.error),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () => ref.invalidate(
                            discussionCommentsProvider(widget.discussionId)),
                        child: const Text('重新加载评论'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            data: (comments) {
              if (comments.isEmpty) {
                return SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.chat_bubble_outline_rounded,
                            size: 40, color: AppColors.textTertiary),
                        const SizedBox(height: 12),
                        Text('还没有评论，来发表第一条吧',
                            style: AppTextStyles.bodySmall),
                      ],
                    ),
                  ),
                );
              }
              return SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, i) => _CommentCard(
                      comment: comments[i],
                      onReply: _startReply,
                      onDeleted: () => ref.invalidate(
                          discussionCommentsProvider(widget.discussionId)),
                    )
                        .animate()
                        .fadeIn(delay: Duration(milliseconds: 50 * i))
                        .slideY(
                            begin: 0.05,
                            delay: Duration(milliseconds: 50 * i)),
                    childCount: comments.length,
                  ),
                ),
              );
            },
          ),
          // Bottom padding
          const SliverToBoxAdapter(child: SizedBox(height: 120)),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildSliverAppBar(Discussion discussion, bool isOwner) {
    return SliverAppBar(
      expandedHeight: 220,
      pinned: true,
      backgroundColor: AppColors.discussion,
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
      actions: [
        if (isOwner)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: CircleAvatar(
              backgroundColor: Colors.white.withOpacity(0.2),
              child: IconButton(
                icon: const Icon(Icons.delete_outline_rounded, size: 18),
                color: Colors.white,
                onPressed: () => _showDeleteDialog(discussion.id),
              ),
            ),
          ),
      ],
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
                  // Tags row
                  if (discussion.tags.isNotEmpty) ...[
                    Wrap(
                      spacing: 6,
                      children: discussion.tags
                          .map((t) => _WhiteTagChip(label: t))
                          .toList(),
                    ),
                    const SizedBox(height: 8),
                  ],
                  // Title
                  Text(
                    discussion.title,
                    style: AppTextStyles.headlineSmall.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 10),
                  // Stats row
                  Row(
                    children: [
                      _InfoChip(
                        icon: Icons.favorite_border_rounded,
                        label: '${discussion.likeCount}',
                      ),
                      const SizedBox(width: 8),
                      _InfoChip(
                        icon: Icons.chat_bubble_outline_rounded,
                        label: '${discussion.commentCount}',
                      ),
                      const SizedBox(width: 8),
                      _InfoChip(
                        icon: Icons.visibility_outlined,
                        label: '${discussion.viewCount}',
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

  Widget _buildBottomBar() {
    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        8,
        16,
        8 + MediaQuery.of(context).viewPadding.bottom,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Reply hint
          if (_replyingToName != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  const Icon(Icons.reply_rounded,
                      size: 14, color: AppColors.discussion),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      '回复 $_replyingToName',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.discussion,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: _cancelReply,
                    child: const Icon(Icons.close_rounded,
                        size: 16, color: AppColors.textTertiary),
                  ),
                ],
              ),
            ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _commentController,
                  focusNode: _focusNode,
                  minLines: 1,
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText: _replyingToName != null
                        ? '回复 $_replyingToName…'
                        : '说点什么…',
                    hintStyle: AppTextStyles.bodySmall,
                    filled: true,
                    fillColor: AppColors.surfaceVariant,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  style: AppTextStyles.bodyMedium,
                  onSubmitted: (_) => _submitComment(),
                ),
              ),
              const SizedBox(width: 10),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: _isSubmitting
                    ? const SizedBox(
                        width: 40,
                        height: 40,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : GestureDetector(
                        onTap: _submitComment,
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            gradient: AppColors.gradientMint,
                            shape: BoxShape.circle,
                            boxShadow: AppColors.shadowSmall,
                          ),
                          child: const Icon(
                            Icons.send_rounded,
                            size: 18,
                            color: Colors.white,
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(int discussionId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('删除讨论'),
        content: const Text('确认删除这条讨论？删除后无法恢复。'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('取消')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await ref
                    .read(apiServiceProvider)
                    .deleteDiscussion(discussionId);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('讨论已删除')),
                  );
                  Navigator.pop(context);
                }
              } catch (_) {
                if (mounted) {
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
}

// ── Discussion body card ──────────────────────────────────────────────────────

class _DiscussionBodyCard extends ConsumerWidget {
  const _DiscussionBodyCard({required this.discussion});
  final Discussion discussion;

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
          // Author row
          Row(
            children: [
              UserAvatar(
                name: discussion.author.nickname,
                avatarUrl: discussion.author.avatarUrl,
                size: 40,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      discussion.author.nickname,
                      style: AppTextStyles.titleMedium,
                    ),
                    Text(
                      _formatTime(discussion.createdAt),
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              // Status badge
              if (discussion.status == ContentStatus.pendingReview)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.warningContainer,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '审核中',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.warning,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          // Title
          Text(discussion.title, style: AppTextStyles.headlineSmall),
          const SizedBox(height: 10),
          // Content
          Text(discussion.content, style: AppTextStyles.bodyMedium),
          // Tags
          if (discussion.tags.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: discussion.tags
                  .map((t) => _GreenTagChip(label: t))
                  .toList(),
            ),
          ],
          // Divider
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(color: AppColors.outlineVariant, height: 1),
          ),
          // Action row
          Row(
            children: [
              LikeButton(
                count: discussion.likeCount,
                isLiked: discussion.isLiked,
                onToggle: () => discussion.isLiked
                    ? ref
                        .read(apiServiceProvider)
                        .unlike('DISCUSSION', discussion.id)
                    : ref
                        .read(apiServiceProvider)
                        .like('DISCUSSION', discussion.id),
                size: 20,
              ),
              const SizedBox(width: 20),
              Row(
                children: [
                  const Icon(Icons.visibility_outlined,
                      size: 16, color: AppColors.textTertiary),
                  const SizedBox(width: 4),
                  Text(
                    '${discussion.viewCount} 次阅读',
                    style: AppTextStyles.labelMedium,
                  ),
                ],
              ),
              const Spacer(),
              Text(
                _formatFullTime(discussion.createdAt),
                style: AppTextStyles.caption,
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return '刚刚';
    if (diff.inMinutes < 60) return '${diff.inMinutes}分钟前';
    if (diff.inHours < 24) return '${diff.inHours}小时前';
    if (diff.inDays < 7) return '${diff.inDays}天前';
    return _formatFullTime(dt);
  }

  String _formatFullTime(DateTime dt) {
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-'
        '${dt.day.toString().padLeft(2, '0')}';
  }
}

// ── Comment card ─────────────────────────────────────────────────────────────

class _CommentCard extends ConsumerWidget {
  const _CommentCard({
    required this.comment,
    required this.onReply,
    required this.onDeleted,
  });

  final Comment comment;
  final void Function(int commentId, String authorName) onReply;
  final VoidCallback onDeleted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider);
    final isOwner =
        currentUser != null && comment.author.id == currentUser.id;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        boxShadow: AppColors.shadowSmall,
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Author row
          Row(
            children: [
              UserAvatar(
                name: comment.author.nickname,
                avatarUrl: comment.author.avatarUrl,
                size: 32,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      comment.author.nickname,
                      style: AppTextStyles.titleSmall.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      _formatTime(comment.createdAt),
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              if (isOwner)
                GestureDetector(
                  onTap: () => _showDeleteCommentHint(context),
                  child: const Icon(Icons.delete_outline_rounded,
                      size: 16, color: AppColors.textTertiary),
                ),
            ],
          ),
          const SizedBox(height: 8),
          // Content
          Text(comment.content, style: AppTextStyles.bodyMedium),
          const SizedBox(height: 10),
          // Action row
          Row(
            children: [
              LikeButton(
                count: comment.likeCount,
                isLiked: comment.isLiked,
                onToggle: () => comment.isLiked
                    ? ref
                        .read(apiServiceProvider)
                        .unlike('COMMENT', comment.id)
                    : ref
                        .read(apiServiceProvider)
                        .like('COMMENT', comment.id),
                size: 16,
                compact: true,
              ),
              const SizedBox(width: 16),
              GestureDetector(
                onTap: () => onReply(comment.id, comment.author.nickname),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.reply_rounded,
                        size: 16, color: AppColors.textTertiary),
                    const SizedBox(width: 4),
                    Text(
                      '回复',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.discussion,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          // Replies (indented)
          if (comment.replies.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(10),
              ),
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: comment.replies
                    .map((reply) => _ReplyItem(
                          reply: reply,
                          onReply: onReply,
                        ))
                    .toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showDeleteCommentHint(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('评论删除功能暂不支持')),
    );
  }

  String _formatTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return '刚刚';
    if (diff.inMinutes < 60) return '${diff.inMinutes}分钟前';
    if (diff.inHours < 24) return '${diff.inHours}小时前';
    if (diff.inDays < 7) return '${diff.inDays}天前';
    return '${dt.month.toString().padLeft(2, '0')}-'
        '${dt.day.toString().padLeft(2, '0')}';
  }
}

// ── Reply item (indented under parent comment) ────────────────────────────────

class _ReplyItem extends ConsumerWidget {
  const _ReplyItem({required this.reply, required this.onReply});
  final Comment reply;
  final void Function(int commentId, String authorName) onReply;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          UserAvatar(
            name: reply.author.nickname,
            avatarUrl: reply.author.avatarUrl,
            size: 24,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      reply.author.nickname,
                      style: AppTextStyles.labelMedium.copyWith(
                        color: AppColors.discussion,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _formatTime(reply.createdAt),
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(reply.content, style: AppTextStyles.bodySmall),
                const SizedBox(height: 4),
                Row(
                  children: [
                    LikeButton(
                      count: reply.likeCount,
                      isLiked: reply.isLiked,
                      onToggle: () => reply.isLiked
                          ? ref
                              .read(apiServiceProvider)
                              .unlike('COMMENT', reply.id)
                          : ref
                              .read(apiServiceProvider)
                              .like('COMMENT', reply.id),
                      size: 13,
                      compact: true,
                    ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: () => onReply(reply.id, reply.author.nickname),
                      child: Text(
                        '回复',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.discussion,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return '刚刚';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return '${diff.inHours}h';
    return '${dt.month.toString().padLeft(2, '0')}-'
        '${dt.day.toString().padLeft(2, '0')}';
  }
}

// ── Helper widgets ────────────────────────────────────────────────────────────

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: Colors.white.withOpacity(0.9)),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTextStyles.caption.copyWith(color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class _WhiteTagChip extends StatelessWidget {
  const _WhiteTagChip({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.25),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.4)),
      ),
      child: Text(
        '# $label',
        style: AppTextStyles.caption.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _GreenTagChip extends StatelessWidget {
  const _GreenTagChip({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.discussionContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        '# $label',
        style: AppTextStyles.caption.copyWith(
          color: AppColors.discussion,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
