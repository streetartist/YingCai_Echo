import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/models/user.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../shared/providers/culture_provider.dart';
import '../../../shared/widgets/gradient_card.dart';

class CultureScreen extends ConsumerWidget {
  const CultureScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cultureAsync = ref.watch(cultureProvider);
    final role = ref.watch(currentRoleProvider);
    final canEdit = role.canPublishDirect; // CLASS_OFFICER+

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: canEdit
          ? FloatingActionButton.extended(
              onPressed: () => _showEditDialog(context, ref, cultureAsync.valueOrNull),
              icon: const Icon(Icons.edit_rounded),
              label: const Text('编辑班级文化'),
              backgroundColor: AppColors.culture,
              foregroundColor: Colors.white,
            )
          : null,
      body: CustomScrollView(
        slivers: [
          _CultureAppBar(),
          cultureAsync.when(
            data: (culture) => SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 36, 20, 20),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _ClassIdentityCard(culture: culture),
                  const SizedBox(height: 20),
                  _ClassEmblemSection(culture: culture),
                  const SizedBox(height: 20),
                  _ClassIntroSection(culture: culture),
                  const SizedBox(height: 20),
                  _ClassHistorySection(culture: culture),
                  const SizedBox(height: 80),
                ]),
              ),
            ),
            loading: () => const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => SliverFillRemaining(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 40, color: AppColors.error),
                      const SizedBox(height: 12),
                      Text('加载失败', style: AppTextStyles.bodyMedium),
                      TextButton(
                        onPressed: () => ref.invalidate(cultureProvider),
                        child: const Text('重试'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(BuildContext context, WidgetRef ref, Map<String, dynamic>? culture) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CultureEditSheet(
        culture: culture,
        onSaved: () => ref.invalidate(cultureProvider),
      ),
    );
  }
}

class _CultureAppBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 200,
      pinned: true,
      backgroundColor: AppColors.culture,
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
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFF59E0B), Color(0xFFFF6B35)],
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                right: -20,
                top: -20,
                child: Container(
                  width: 160,
                  height: 160,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.08),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Positioned(
                left: -30,
                bottom: 20,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 60, 20, 36),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      const Text('🏫', style: TextStyle(fontSize: 40)),
                      const SizedBox(height: 8),
                      Text(
                        '班级文化',
                        style: AppTextStyles.headlineLarge.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '我们的故事，从这里开始',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: Colors.white.withOpacity(0.9),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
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

class _ClassIdentityCard extends StatelessWidget {
  const _ClassIdentityCard({required this.culture});
  final Map<String, dynamic>? culture;

  @override
  Widget build(BuildContext context) {
    final name = culture?['className'] as String? ?? '未设置班级名称';
    final slogan = culture?['slogan'] as String? ?? '未设置班级口号';

    return GradientCard(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFF59E0B), Color(0xFFFF8C00)],
      ),
      borderRadius: 20,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withOpacity(0.4)),
                ),
                child: const Center(
                  child: Text('✨', style: TextStyle(fontSize: 28)),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: AppTextStyles.headlineMedium.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '英才回响',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              slogan,
              style: AppTextStyles.bodyMedium.copyWith(
                color: Colors.white,
                fontStyle: FontStyle.italic,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1);
  }
}

class _ClassEmblemSection extends StatelessWidget {
  const _ClassEmblemSection({required this.culture});
  final Map<String, dynamic>? culture;

  @override
  Widget build(BuildContext context) {
    final emblemUrl = culture?['emblemUrl'] as String?;
    final flagUrl = culture?['flagUrl'] as String?;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppColors.shadowCard,
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('班级标识', style: AppTextStyles.headlineSmall),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _EmblemItem(
                  label: '班徽',
                  icon: Icons.shield_rounded,
                  color: AppColors.culture,
                  imageUrl: emblemUrl,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _EmblemItem(
                  label: '班旗',
                  icon: Icons.flag_rounded,
                  color: AppColors.primary,
                  imageUrl: flagUrl,
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1);
  }
}

class _EmblemItem extends StatelessWidget {
  const _EmblemItem({
    required this.label,
    required this.icon,
    required this.color,
    this.imageUrl,
  });

  final String label;
  final IconData icon;
  final Color color;
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: (imageUrl != null && imageUrl!.isNotEmpty)
          ? ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.network(
                imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _placeholder(),
              ),
            )
          : _placeholder(),
    );
  }

  Widget _placeholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 44, color: color.withOpacity(0.6)),
        const SizedBox(height: 8),
        Text(label, style: AppTextStyles.titleMedium.copyWith(color: color)),
        Text('暂未上传', style: AppTextStyles.caption),
      ],
    );
  }
}

class _ClassIntroSection extends StatelessWidget {
  const _ClassIntroSection({required this.culture});
  final Map<String, dynamic>? culture;

  @override
  Widget build(BuildContext context) {
    final intro = culture?['introduction'] as String? ?? '暂无班级简介';

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppColors.shadowCard,
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  color: AppColors.culture,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 10),
              Text('班级简介', style: AppTextStyles.headlineSmall),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            intro,
            style: AppTextStyles.bodyMedium.copyWith(height: 1.8),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1);
  }
}

class _ClassHistorySection extends StatelessWidget {
  const _ClassHistorySection({required this.culture});
  final Map<String, dynamic>? culture;

  @override
  Widget build(BuildContext context) {
    final historyJson = culture?['history'] as String?;
    List<dynamic> events = [];
    if (historyJson != null && historyJson.isNotEmpty) {
      try {
        events = json.decode(historyJson) as List<dynamic>;
      } catch (_) {
        events = [];
      }
    }

    if (events.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppColors.shadowCard,
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 10),
              Text('班级历史', style: AppTextStyles.headlineSmall),
            ],
          ),
          const SizedBox(height: 16),
          ...events.asMap().entries.map((entry) {
            final (i, event) = (entry.key, entry.value as Map<String, dynamic>);
            return _TimelineItem(
              year: event['year']?.toString() ?? '',
              title: event['title']?.toString() ?? '',
              description: event['desc']?.toString() ?? '',
              isLast: i == events.length - 1,
            );
          }),
        ],
      ),
    ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1);
  }
}

class _TimelineItem extends StatelessWidget {
  const _TimelineItem({
    required this.year,
    required this.title,
    required this.description,
    required this.isLast,
  });

  final String year;
  final String title;
  final String description;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 52,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  decoration: BoxDecoration(
                    gradient: AppColors.gradientPrimary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    year,
                    style: AppTextStyles.badge.copyWith(fontSize: 11),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      color: AppColors.outlineVariant,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.titleMedium),
                  const SizedBox(height: 4),
                  Text(description, style: AppTextStyles.bodySmall),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Culture Edit Sheet ────────────────────────────────────────────────────────

class _CultureEditSheet extends ConsumerStatefulWidget {
  const _CultureEditSheet({required this.culture, required this.onSaved});
  final Map<String, dynamic>? culture;
  final VoidCallback onSaved;

  @override
  ConsumerState<_CultureEditSheet> createState() => _CultureEditSheetState();
}

class _CultureEditSheetState extends ConsumerState<_CultureEditSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _sloganCtrl;
  late final TextEditingController _introCtrl;
  late final TextEditingController _emblemUrlCtrl;
  late final TextEditingController _flagUrlCtrl;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final c = widget.culture;
    _nameCtrl = TextEditingController(text: c?['className'] as String? ?? '');
    _sloganCtrl = TextEditingController(text: c?['slogan'] as String? ?? '');
    _introCtrl = TextEditingController(text: c?['introduction'] as String? ?? '');
    _emblemUrlCtrl = TextEditingController(text: c?['emblemUrl'] as String? ?? '');
    _flagUrlCtrl = TextEditingController(text: c?['flagUrl'] as String? ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _sloganCtrl.dispose();
    _introCtrl.dispose();
    _emblemUrlCtrl.dispose();
    _flagUrlCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      minChildSize: 0.5,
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
                      color: AppColors.cultureContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.school_rounded, color: AppColors.culture, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Text('编辑班级文化', style: AppTextStyles.headlineSmall),
                ],
              ),
              const SizedBox(height: 24),
              _buildField('班级名称', _nameCtrl, '如：英才班 2021 级'),
              const SizedBox(height: 16),
              _buildField('班级口号', _sloganCtrl, '如：For You. — With You. — Together'),
              const SizedBox(height: 16),
              _buildField('班级简介', _introCtrl, '介绍班级的历史、文化、特点…', maxLines: 4),
              const SizedBox(height: 16),
              _buildField('班徽图片 URL', _emblemUrlCtrl, 'https://...（可选）'),
              const SizedBox(height: 16),
              _buildField('班旗图片 URL', _flagUrlCtrl, 'https://...（可选）'),
              const SizedBox(height: 28),
              ElevatedButton(
                onPressed: _isLoading ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.culture,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 52),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(Colors.white)),
                      )
                    : const Text('保存'),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  Widget _buildField(String label, TextEditingController ctrl, String hint, {int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.titleMedium),
        const SizedBox(height: 8),
        TextField(
          controller: ctrl,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ],
    );
  }

  Future<void> _save() async {
    setState(() => _isLoading = true);
    try {
      await ref.read(apiServiceProvider).updateCulture({
        if (_nameCtrl.text.trim().isNotEmpty) 'className': _nameCtrl.text.trim(),
        if (_sloganCtrl.text.trim().isNotEmpty) 'slogan': _sloganCtrl.text.trim(),
        if (_introCtrl.text.trim().isNotEmpty) 'introduction': _introCtrl.text.trim(),
        if (_emblemUrlCtrl.text.trim().isNotEmpty) 'emblemUrl': _emblemUrlCtrl.text.trim(),
        if (_flagUrlCtrl.text.trim().isNotEmpty) 'flagUrl': _flagUrlCtrl.text.trim(),
      });
      widget.onSaved();
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('班级文化已更新')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('保存失败，请稍后再试')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}