import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/network/api_service.dart';

class DiaryCreateScreen extends ConsumerStatefulWidget {
  const DiaryCreateScreen({super.key});

  @override
  ConsumerState<DiaryCreateScreen> createState() => _DiaryCreateScreenState();
}

class _DiaryCreateScreenState extends ConsumerState<DiaryCreateScreen> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _contentController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_titleController.text.trim().isEmpty ||
        _contentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请填写标题和内容')),
      );
      return;
    }
    setState(() => _isLoading = true);
    try {
      // 第一步：创建日志（服务端 CreateDiaryDto 不含 content 字段）
      final diaryId = await ref.read(apiServiceProvider).createDiary({
        'title': _titleController.text.trim(),
        if (_descController.text.trim().isNotEmpty)
          'description': _descController.text.trim(),
      });
      // 第二步：创建首楼内容
      await ref.read(apiServiceProvider).addDiaryFloor(diaryId, _contentController.text.trim());
      if (mounted) {
        // replace 把 /diary/create 换成 /diary/:id，保留 /diary 在返回栈中
        context.replace('/diary/$diaryId');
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('发起新日志'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: TextButton(
              onPressed: _isLoading ? null : _submit,
              child: _isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(
                      '发布',
                      style: AppTextStyles.buttonText.copyWith(
                        color: AppColors.diary,
                      ),
                    ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Info banner
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.diaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline_rounded, color: AppColors.diary, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '你发起日志后，其他同学可以在你的基础上续写楼层，共同创作班级故事。',
                    style: AppTextStyles.bodySmall.copyWith(color: AppColors.diary),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Title
          Text('日志标题', style: AppTextStyles.titleMedium),
          const SizedBox(height: 8),
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(
              hintText: '给这段故事起个名字…',
              counterText: '',
            ),
            maxLength: 30,
          ),
          const SizedBox(height: 20),

          // Description
          Text('简介（选填）', style: AppTextStyles.titleMedium),
          const SizedBox(height: 8),
          TextField(
            controller: _descController,
            decoration: const InputDecoration(
              hintText: '简单描述一下这个日志的主题…',
            ),
            maxLines: 2,
          ),
          const SizedBox(height: 20),

          // First floor content
          Row(
            children: [
              Text('首楼内容', style: AppTextStyles.titleMedium),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.diaryContainer,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '1F',
                  style: AppTextStyles.badge.copyWith(color: AppColors.diary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _contentController,
            decoration: const InputDecoration(
              hintText: '写下 1 楼的内容，开启这段共创之旅…',
            ),
            maxLines: 10,
            minLines: 6,
          ),
          const SizedBox(height: 16),

          // Image upload
          _ImageUploadArea(),
          const SizedBox(height: 100),
        ],
      ),
    );
  }
}

class _ImageUploadArea extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        height: 80,
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.outline,
            style: BorderStyle.solid,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.add_photo_alternate_outlined, color: AppColors.textSecondary),
            const SizedBox(width: 8),
            Text(
              '添加图片（最多 9 张）',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
