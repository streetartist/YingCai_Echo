import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/network/api_service.dart';
import '../../../shared/models/content.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../shared/providers/diary_provider.dart';
import '../../../shared/widgets/user_avatar.dart';
import '../../../shared/widgets/like_button.dart';

class DiaryDetailScreen extends ConsumerStatefulWidget {
  const DiaryDetailScreen({super.key, required this.diaryId});
  final int diaryId;

  @override
  ConsumerState<DiaryDetailScreen> createState() => _DiaryDetailScreenState();
}

class _DiaryDetailScreenState extends ConsumerState<DiaryDetailScreen> {
  bool _showAddFloor = false;
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final diaryAsync = ref.watch(diaryDetailProvider(widget.diaryId));

    return diaryAsync.when(
      data: (diary) => _buildScaffold(diary),
      loading: () => Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(backgroundColor: AppColors.diary),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.diary,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 40, color: AppColors.error),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () =>
                    ref.invalidate(diaryDetailProvider(widget.diaryId)),
                child: const Text('重试'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScaffold(ClassDiary diary) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(diary),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, i) {
                  if (i < diary.floors.length) {
                    return _FloorCard(
                      floor: diary.floors[i],
                      isFirst: i == 0,
                      isLast: i == diary.floors.length - 1,
                      diaryId: widget.diaryId,
                      onDeleted: () => ref.invalidate(diaryDetailProvider(widget.diaryId)),
                    )
                        .animate()
                        .fadeIn(delay: Duration(milliseconds: 60 * i))
                        .slideX(
                          begin: i.isEven ? -0.05 : 0.05,
                          delay: Duration(milliseconds: 60 * i),
                        );
                  }
                  return const SizedBox(height: 100);
                },
                childCount: diary.floors.length + 1,
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(diary),
    );
  }

  Widget _buildAppBar(ClassDiary diary) {
    return SliverAppBar(
      expandedHeight: 200,
      pinned: true,
      backgroundColor: AppColors.diary,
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
          decoration: const BoxDecoration(gradient: AppColors.gradientSky),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    diary.title,
                    style: AppTextStyles.headlineLarge.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _InfoChip(
                        label: '${diary.floorCount}楼',
                        icon: Icons.layers_rounded,
                      ),
                      const SizedBox(width: 8),
                      _InfoChip(
                        label: '${diary.participantCount}人参与',
                        icon: Icons.people_rounded,
                      ),
                      const SizedBox(width: 8),
                      _InfoChip(
                        label: '${diary.viewCount}次阅读',
                        icon: Icons.visibility_rounded,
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

  Widget _buildBottomBar(ClassDiary diary) {
    if (diary.status == DiaryStatus.closed) {
      return Container(
        padding: EdgeInsets.fromLTRB(
          20,
          12,
          20,
          12 + MediaQuery.of(context).viewPadding.bottom,
        ),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          boxShadow: [],
        ),
        child: Container(
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.lock_rounded,
                    size: 16, color: AppColors.textSecondary),
                const SizedBox(width: 6),
                Text(
                  '日志已封楼，不可继续添加',
                  style: AppTextStyles.bodySmall,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: EdgeInsets.fromLTRB(
        16,
        12,
        16,
        12 + MediaQuery.of(context).viewPadding.bottom,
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
      child: _showAddFloor
          ? _FloorInput(
              controller: _controller,
              onSubmit: _submitFloor,
              onCancel: () => setState(() {
                _showAddFloor = false;
                _controller.clear();
              }),
            )
          : ElevatedButton.icon(
              onPressed: () => setState(() => _showAddFloor = true),
              icon: const Icon(Icons.edit_rounded, size: 18),
              label: const Text('我也来写一楼'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.diary,
                minimumSize: const Size(double.infinity, 52),
              ),
            ),
    );
  }

  Future<void> _submitFloor() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    try {
      await ref.read(apiServiceProvider).addDiaryFloor(widget.diaryId, text);
      if (mounted) {
        setState(() {
          _showAddFloor = false;
          _controller.clear();
        });
        ref.invalidate(diaryDetailProvider(widget.diaryId));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('发布失败，请稍后再试'),
              backgroundColor: Colors.red.shade600),
        );
      }
    }
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.label, required this.icon});
  final String label;
  final IconData icon;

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
          Icon(icon, size: 12, color: Colors.white.withOpacity(0.9)),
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

class _FloorCard extends ConsumerWidget {
  const _FloorCard({
    required this.floor,
    required this.isFirst,
    required this.isLast,
    required this.diaryId,
    required this.onDeleted,
  });

  final DiaryFloor floor;
  final bool isFirst;
  final bool isLast;
  final int diaryId;
  final VoidCallback onDeleted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline column
          Column(
            children: [
              _FloorBadge(
                floorNumber: floor.floorNumber ?? 0,
                isFirst: isFirst,
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          AppColors.diary.withOpacity(0.5),
                          AppColors.diary.withOpacity(0.1),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(1),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          // Content card
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                boxShadow: AppColors.shadowCard,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Author header
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
                    child: Row(
                      children: [
                        UserAvatar(
                          name: floor.author.nickname,
                          avatarUrl: floor.author.avatarUrl,
                          size: 36,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                floor.author.nickname,
                                style: AppTextStyles.titleMedium,
                              ),
                              Text(
                                _formatTime(floor.createdAt),
                                style: AppTextStyles.caption,
                              ),
                            ],
                          ),
                        ),
                        if (floor.status == ContentStatus.pendingReview)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.warningContainer,
                              borderRadius: BorderRadius.circular(4),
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
                  ),
                  // Content
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Text(
                      floor.content,
                      style: AppTextStyles.bodyMedium,
                    ),
                  ),
                  // Images
                  if (floor.imageUrls.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    _ImageGrid(urls: floor.imageUrls),
                  ],
                  // Actions
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
                    child: Row(
                      children: [
                        LikeButton(
                          count: floor.likeCount,
                          isLiked: floor.isLiked,
                          onToggle: () => floor.isLiked
                              ? ref
                                  .read(apiServiceProvider)
                                  .unlike('FLOOR', floor.id)
                              : ref
                                  .read(apiServiceProvider)
                                  .like('FLOOR', floor.id),
                        ),
                        const Spacer(),
                        _FloorMoreMenu(
                          floor: floor,
                          diaryId: diaryId,
                          onDeleted: onDeleted,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}分钟前';
    if (diff.inHours < 24) return '${diff.inHours}小时前';
    return '${dt.month}-${dt.day}';
  }
}

class _FloorBadge extends StatelessWidget {
  const _FloorBadge({required this.floorNumber, required this.isFirst});
  final int floorNumber;
  final bool isFirst;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        gradient: isFirst ? AppColors.gradientSky : null,
        color: isFirst ? null : AppColors.diaryContainer,
        borderRadius: BorderRadius.circular(12),
        boxShadow: isFirst ? AppColors.shadowSmall : null,
      ),
      child: Center(
        child: Text(
          '${floorNumber}F',
          style: AppTextStyles.labelMedium.copyWith(
            color: isFirst ? Colors.white : AppColors.diary,
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}

class _ImageGrid extends StatelessWidget {
  const _ImageGrid({required this.urls});
  final List<String> urls;

  @override
  Widget build(BuildContext context) {
    if (urls.length == 1) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.network(
            urls[0],
            height: 180,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: GridView.count(
        crossAxisCount: urls.length <= 2 ? 2 : 3,
        mainAxisSpacing: 4,
        crossAxisSpacing: 4,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        children: urls
            .take(9)
            .map(
              (url) => ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(url, fit: BoxFit.cover),
              ),
            )
            .toList(),
      ),
    );
  }
}

class _FloorMoreMenu extends ConsumerWidget {
  const _FloorMoreMenu({
    required this.floor,
    required this.diaryId,
    required this.onDeleted,
  });

  final DiaryFloor floor;
  final int diaryId;
  final VoidCallback onDeleted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider);
    final isOwner = currentUser != null && floor.author.id == currentUser.id;
    if (!isOwner) return const SizedBox.shrink();

    return GestureDetector(
      onTap: () => _showDeleteDialog(context, ref),
      child: const Icon(
        Icons.delete_outline_rounded,
        size: 18,
        color: AppColors.textTertiary,
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('删除楼层'),
        content: const Text('确认删除这一楼？删除后无法恢复。'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await ref.read(apiServiceProvider).deleteDiaryFloor(diaryId, floor.id);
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
}

class _FloorInput extends StatelessWidget {
  const _FloorInput({
    required this.controller,
    required this.onSubmit,
    required this.onCancel,
  });

  final TextEditingController controller;
  final VoidCallback onSubmit;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          controller: controller,
          maxLines: 4,
          minLines: 2,
          decoration: InputDecoration(
            hintText: '写下你的内容，续接上一楼的故事…',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          autofocus: true,
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: onCancel,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 44),
                ),
                child: const Text('取消'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: ElevatedButton(
                onPressed: onSubmit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.diary,
                  minimumSize: const Size(0, 44),
                ),
                child: const Text('提交'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
