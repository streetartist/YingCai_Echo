import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user.dart';
import '../../core/network/api_client.dart';

class AuthState {
  final User? user;

  const AuthState({this.user});

  bool get isLoggedIn => user != null;
  bool get isPending => user?.isPending ?? false;
  bool get isApproved => user?.isApproved ?? false;
}

// ── Notifier ──────────────────────────────────────────────────────────────────

class AuthStateNotifier extends AsyncNotifier<AuthState> {
  @override
  Future<AuthState> build() async {
    // 启动时从 secure storage 恢复登录态
    final storage = ref.read(secureStorageProvider);
    final token = await storage.read(key: 'access_token');
    if (token == null) return const AuthState();

    try {
      final user = await _fetchMe();
      return AuthState(user: user);
    } on DioException catch (e) {
      // 只有明确的 401（token 无效）才清除凭证
      if (e.response?.statusCode == 401) {
        await storage.deleteAll();
      }
      return const AuthState();
    } catch (_) {
      // 网络超时、解析异常等 — 不清除 token，下次启动可重试
      return const AuthState();
    }
  }

  Future<void> login({required String username, required String password}) async {
    state = const AsyncValue.loading();
    try {
      final dio = ref.read(dioProvider);
      final response = await dio.post('/auth/login', data: {
        'username': username,
        'password': password,
      });
      final data = response.data['data'] as Map<String, dynamic>;

      final storage = ref.read(secureStorageProvider);
      await storage.write(key: 'access_token', value: data['accessToken'] as String);
      await storage.write(key: 'refresh_token', value: data['refreshToken'] as String);

      final user = User.fromJson(data['user'] as Map<String, dynamic>);
      state = AsyncValue.data(AuthState(user: user));
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> register({
    required String username,
    required String password,
    required String nickname,
    required String inviteCode,
  }) async {
    state = const AsyncValue.loading();
    try {
      final dio = ref.read(dioProvider);
      final response = await dio.post('/auth/register', data: {
        'username': username,
        'password': password,
        'nickname': nickname,
        'inviteCode': inviteCode,
      });
      final data = response.data['data'] as Map<String, dynamic>;

      final storage = ref.read(secureStorageProvider);
      await storage.write(key: 'access_token', value: data['accessToken'] as String);
      await storage.write(key: 'refresh_token', value: data['refreshToken'] as String);

      final user = User.fromJson(data['user'] as Map<String, dynamic>);
      state = AsyncValue.data(AuthState(user: user));
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> logout() async {
    try {
      final dio = ref.read(dioProvider);
      await dio.post('/auth/logout');
    } catch (_) {}
    final storage = ref.read(secureStorageProvider);
    await storage.deleteAll();
    state = const AsyncValue.data(AuthState());
  }

  Future<void> refreshUser() async {
    try {
      final user = await _fetchMe();
      state = AsyncValue.data(AuthState(user: user));
    } catch (_) {}
  }

  Future<User> _fetchMe() async {
    final dio = ref.read(dioProvider);
    final response = await dio.get('/users/me');
    return User.fromJson(response.data['data'] as Map<String, dynamic>);
  }
}

// ── Providers (keepAlive — 全局存活，不随页面销毁) ────────────────────────────

/// 主 auth provider — keepAlive 确保登录态全局持久
final authStateNotifierProvider =
    AsyncNotifierProvider<AuthStateNotifier, AuthState>(
  AuthStateNotifier.new,
);

/// 当前用户 — keepAlive
final currentUserProvider = Provider<User?>((ref) {
  return ref.watch(authStateNotifierProvider).valueOrNull?.user;
});

/// 当前角色 — keepAlive
final currentRoleProvider = Provider<UserRole>((ref) {
  return ref.watch(currentUserProvider)?.role ?? UserRole.member;
});
