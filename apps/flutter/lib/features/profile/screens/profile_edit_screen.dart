import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/network/api_service.dart';
import '../../../shared/providers/auth_provider.dart';

class ProfileEditScreen extends ConsumerStatefulWidget {
  const ProfileEditScreen({super.key});

  @override
  ConsumerState<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends ConsumerState<ProfileEditScreen> {
  final _nicknameController = TextEditingController();
  final _bioController = TextEditingController();
  final _hometownController = TextEditingController();
  DateTime? _birthday;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(currentUserProvider);
    _nicknameController.text = user?.nickname ?? '';
    _bioController.text = user?.profile?.bio ?? '';
    _hometownController.text = user?.profile?.hometown ?? '';
    _birthday = user?.profile?.birthday;
  }

  @override
  void dispose() {
    _nicknameController.dispose();
    _bioController.dispose();
    _hometownController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('编辑个人资料'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: TextButton(
              onPressed: _isLoading ? null : _save,
              child: _isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(
                      '保存',
                      style: AppTextStyles.buttonText.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Avatar
          Center(
            child: Stack(
              children: [
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    gradient: AppColors.gradientPrimary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.person_rounded, size: 44, color: Colors.white),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: GestureDetector(
                    onTap: () {},
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Icon(Icons.camera_alt_rounded, size: 14, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          _SectionLabel(label: '基本信息'),
          const SizedBox(height: 12),
          _FormField(
            label: '昵称',
            controller: _nicknameController,
            hintText: '你的昵称',
            maxLength: 20,
          ),
          const SizedBox(height: 14),
          _FormField(
            label: '家乡',
            controller: _hometownController,
            hintText: '你来自哪里？',
          ),
          const SizedBox(height: 14),
          // Birthday picker
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('生日', style: AppTextStyles.labelMedium),
              const SizedBox(height: 6),
              GestureDetector(
                onTap: _pickBirthday,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.outline),
                    borderRadius: BorderRadius.circular(12),
                    color: AppColors.surface,
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.cake_rounded, size: 18, color: AppColors.birthday),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _birthday != null
                              ? DateFormat('yyyy年MM月dd日').format(_birthday!)
                              : '设置你的生日（将出现在生日墙）',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: _birthday != null
                                ? AppColors.textPrimary
                                : AppColors.textTertiary,
                          ),
                        ),
                      ),
                      if (_birthday != null)
                        GestureDetector(
                          onTap: () => setState(() => _birthday = null),
                          child: Icon(Icons.clear_rounded, size: 16, color: AppColors.textTertiary),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _SectionLabel(label: '个人简介'),
          const SizedBox(height: 12),
          TextField(
            controller: _bioController,
            decoration: const InputDecoration(
              hintText: '介绍一下自己…',
            ),
            maxLines: 5,
            maxLength: 200,
          ),
        ],
      ),
    );
  }

  Future<void> _pickBirthday() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthday ?? DateTime(2000, 1, 1),
      firstDate: DateTime(1970),
      lastDate: DateTime.now(),
      helpText: '选择生日',
    );
    if (picked != null && mounted) {
      setState(() => _birthday = picked);
    }
  }

  Future<void> _save() async {
    setState(() => _isLoading = true);
    try {
      final data = <String, dynamic>{
        'nickname': _nicknameController.text.trim(),
        'profile': {
          'bio': _bioController.text.trim(),
          'hometown': _hometownController.text.trim(),
          if (_birthday != null) 'birthday': _birthday!.toIso8601String().split('T').first,
        },
      };
      await ref.read(apiServiceProvider).updateProfile(data);
      // Refresh auth state to get updated user
      await ref.read(authStateNotifierProvider.notifier).refreshUser();
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('保存成功')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('保存失败，请稍后再试'),
            backgroundColor: Colors.red.shade600,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: AppTextStyles.titleMedium.copyWith(color: AppColors.textSecondary),
    );
  }
}

class _FormField extends StatelessWidget {
  const _FormField({
    required this.label,
    required this.controller,
    required this.hintText,
    this.maxLength,
  });

  final String label;
  final TextEditingController controller;
  final String hintText;
  final int? maxLength;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.labelMedium),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          decoration: InputDecoration(hintText: hintText),
          maxLength: maxLength,
          buildCounter: maxLength == null
              ? null
              : (_, {required currentLength, required isFocused, maxLength}) =>
                  const SizedBox.shrink(),
        ),
      ],
    );
  }
}
