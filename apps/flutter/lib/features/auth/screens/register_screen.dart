import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/network/api_service.dart';
import '../../../shared/providers/auth_provider.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _inviteCodeCtrl = TextEditingController();
  final _nicknameCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool? _inviteCodeValid;
  bool _checkingInviteCode = false;

  @override
  void dispose() {
    _inviteCodeCtrl.dispose();
    _nicknameCtrl.dispose();
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    super.dispose();
  }

  Future<void> _checkInviteCode() async {
    final code = _inviteCodeCtrl.text.trim().toUpperCase();
    if (code.length < 6) return;

    setState(() => _checkingInviteCode = true);
    try {
      final api = ref.read(apiServiceProvider);
      final valid = await api.validateInviteCode(code);
      setState(() => _inviteCodeValid = valid);
    } catch (_) {
      setState(() => _inviteCodeValid = false);
    } finally {
      setState(() => _checkingInviteCode = false);
    }
  }

  Future<void> _register() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_inviteCodeValid != true) {
      _showError('请输入有效的邀请码');
      return;
    }

    setState(() => _isLoading = true);
    try {
      await ref.read(authStateNotifierProvider.notifier).register(
        username: _usernameCtrl.text.trim(),
        password: _passwordCtrl.text,
        nickname: _nicknameCtrl.text.trim(),
        inviteCode: _inviteCodeCtrl.text.trim().toUpperCase(),
      );
      // 注册成功后路由自动跳转（由 auth 状态监听处理）
    } catch (e) {
      if (mounted) _showError(_extractError(e));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red.shade600),
    );
  }

  String _extractError(Object e) {
    final str = e.toString();
    if (str.contains('邀请码')) return '邀请码无效或已被使用';
    if (str.contains('用户名已被')) return '该用户名已被占用，请换一个';
    return '注册失败，请稍后再试';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('注册账号'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '加入英才回响',
                style: AppTextStyles.headlineLarge,
              ).animate().fadeIn(),
              const SizedBox(height: 4),
              Text(
                '使用邀请码创建你的账号',
                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
              ).animate().fadeIn(delay: 100.ms),
              const SizedBox(height: 32),

              // ─── 邀请码 ─────────────────────────────────────────
              _SectionLabel(label: '邀请码'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _inviteCodeCtrl,
                textCapitalization: TextCapitalization.characters,
                onChanged: (v) {
                  if (_inviteCodeValid != null) setState(() => _inviteCodeValid = null);
                },
                onEditingComplete: _checkInviteCode,
                decoration: InputDecoration(
                  hintText: '请输入8位邀请码',
                  prefixIcon: const Icon(Icons.vpn_key_outlined),
                  suffixIcon: _checkingInviteCode
                      ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                        )
                      : _inviteCodeValid == true
                          ? const Icon(Icons.check_circle_rounded, color: Colors.green)
                          : _inviteCodeValid == false
                              ? const Icon(Icons.cancel_rounded, color: Colors.red)
                              : TextButton(
                                  onPressed: _checkInviteCode,
                                  child: const Text('验证'),
                                ),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return '请输入邀请码';
                  if (_inviteCodeValid == false) return '邀请码无效或已被使用';
                  return null;
                },
              ),
              if (_inviteCodeValid == true)
                Padding(
                  padding: const EdgeInsets.only(top: 6, left: 4),
                  child: Text('邀请码有效', style: AppTextStyles.caption.copyWith(color: Colors.green)),
                ),
              const SizedBox(height: 20),

              // ─── 昵称 ────────────────────────────────────────────
              _SectionLabel(label: '昵称'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _nicknameCtrl,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  hintText: '你的显示名称',
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return '请输入昵称';
                  if (v.trim().length > 20) return '昵称不超过20字';
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // ─── 账号 ────────────────────────────────────────────
              _SectionLabel(label: '账号'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _usernameCtrl,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  hintText: '3-20位，字母/数字/下划线',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return '请输入账号';
                  if (v.trim().length < 3) return '账号至少3位';
                  if (v.trim().length > 20) return '账号不超过20位';
                  if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(v.trim())) return '只能包含字母、数字、下划线';
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // ─── 密码 ────────────────────────────────────────────
              _SectionLabel(label: '密码'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _passwordCtrl,
                obscureText: _obscurePassword,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  hintText: '至少8位',
                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                  suffixIcon: IconButton(
                    icon: Icon(_obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                    onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                  ),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return '请输入密码';
                  if (v.length < 8) return '密码至少8位';
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // ─── 确认密码 ─────────────────────────────────────────
              _SectionLabel(label: '确认密码'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _confirmPasswordCtrl,
                obscureText: _obscureConfirm,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _register(),
                decoration: InputDecoration(
                  hintText: '再次输入密码',
                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                  suffixIcon: IconButton(
                    icon: Icon(_obscureConfirm ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                    onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                  ),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return '请确认密码';
                  if (v != _passwordCtrl.text) return '两次密码不一致';
                  return null;
                },
              ),
              const SizedBox(height: 36),

              // ─── 注册按钮 ──────────────────────────────────────────
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: _isLoading ? null : _register,
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('注册并加入'),
                ),
              ),
              const SizedBox(height: 16),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('已有账号？', style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
                  const SizedBox(width: 4),
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: Text(
                      '去登录',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: AppTextStyles.labelMedium.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
