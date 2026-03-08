import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/auth/screens/pending_approval_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/birthday/screens/birthday_screen.dart';
import '../../features/diary/screens/diary_list_screen.dart';
import '../../features/diary/screens/diary_detail_screen.dart';
import '../../features/diary/screens/diary_create_screen.dart';
import '../../features/tree_hole/screens/tree_hole_screen.dart';
import '../../features/discussion/screens/discussion_screen.dart';
import '../../features/discussion/screens/discussion_detail_screen.dart';
import '../../features/activity/screens/activity_screen.dart';
import '../../features/activity/screens/activity_detail_screen.dart';
import '../../features/culture/screens/culture_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/profile/screens/profile_edit_screen.dart';
import '../../features/profile/screens/members_screen.dart';
import '../../features/profile/screens/user_profile_screen.dart';
import '../../features/profile/screens/about_screen.dart';
import '../../features/admin/screens/admin_screen.dart';
import '../../features/home/screens/discover_screen.dart';
import '../../shared/providers/auth_provider.dart';
import '../../shared/widgets/main_shell.dart';

/// keepAlive — 路由全局存活，不随页面销毁
/// GoRouter 只创建一次，用 _AuthNotifier refreshListenable 在 auth 状态变化时
/// 触发 redirect 重新计算，不重建整个 Router
final routerProvider = Provider<GoRouter>((ref) {
  final notifier = _AuthChangeNotifier();

  // auth 状态变化时通知 GoRouter 重新走 redirect
  ref.listen(authStateNotifierProvider, (_, __) => notifier.notify());

  final router = GoRouter(
    initialLocation: '/home',
    debugLogDiagnostics: false,
    refreshListenable: notifier,
    redirect: (context, state) {
      // 直接从 container 读取最新 auth 状态，不依赖闭包捕获
      final authAsync = ProviderScope.containerOf(context, listen: false)
          .read(authStateNotifierProvider);

      // auth 初始化中不跳转，避免登录页闪烁
      if (authAsync.isLoading) return null;

      final isLoggedIn = authAsync.valueOrNull?.isLoggedIn ?? false;
      final isPending = authAsync.valueOrNull?.isPending ?? false;
      final isAuthRoute = state.matchedLocation.startsWith('/login') ||
          state.matchedLocation.startsWith('/register');

      if (!isLoggedIn && !isAuthRoute) return '/login';
      if (isLoggedIn && isPending && !state.matchedLocation.startsWith('/pending')) {
        return '/pending';
      }
      if (isLoggedIn && !isPending && isAuthRoute) return '/home';
      return null;
    },
    routes: [
      // ── Auth ─────────────────────────────────────────────────────────
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (_, __) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/pending',
        name: 'pending',
        builder: (_, __) => const PendingApprovalScreen(),
      ),

      // ── Shell (Bottom Navigation) ─────────────────────────────────────
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => MainShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/home',
              name: 'home',
              builder: (_, __) => const HomeScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/diary',
              name: 'diary',
              builder: (_, __) => const DiaryListScreen(),
              routes: [
                // 静态段 create 必须在参数段 :id 之前，否则 /diary/create 会被 :id 捕获
                GoRoute(
                  path: 'create',
                  name: 'diary-create',
                  builder: (_, __) => const DiaryCreateScreen(),
                ),
                GoRoute(
                  path: ':id',
                  name: 'diary-detail',
                  builder: (_, state) => DiaryDetailScreen(
                    diaryId: int.parse(state.pathParameters['id']!),
                  ),
                ),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/discover',
              name: 'discover',
              builder: (_, __) => const DiscoverPage(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/profile',
              name: 'profile',
              builder: (_, __) => const ProfileScreen(),
              routes: [
                GoRoute(
                  path: 'edit',
                  name: 'profile-edit',
                  builder: (_, __) => const ProfileEditScreen(),
                ),
              ],
            ),
          ]),
        ],
      ),

      // ── Standalone Routes ─────────────────────────────────────────────
      GoRoute(
        path: '/birthday',
        name: 'birthday',
        builder: (_, __) => const BirthdayScreen(),
      ),
      GoRoute(
        path: '/tree-hole',
        name: 'tree-hole',
        builder: (_, __) => const TreeHoleScreen(),
      ),
      GoRoute(
        path: '/activity',
        name: 'activity',
        builder: (_, __) => const ActivityScreen(),
        routes: [
          GoRoute(
            path: ':id',
            name: 'activity-detail',
            builder: (_, state) => ActivityDetailScreen(
              activityId: int.parse(state.pathParameters['id']!),
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/discussion',
        name: 'discussion',
        builder: (_, __) => const DiscussionScreen(),
        routes: [
          GoRoute(
            path: ':id',
            name: 'discussion-detail',
            builder: (_, state) => DiscussionDetailScreen(
              discussionId: int.parse(state.pathParameters['id']!),
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/culture',
        name: 'culture',
        builder: (_, __) => const CultureScreen(),
      ),
      GoRoute(
        path: '/members',
        name: 'members',
        builder: (_, __) => const MembersScreen(),
      ),
      GoRoute(
        path: '/user-profile/:id',
        name: 'user-profile',
        builder: (_, state) => UserProfileScreen(
          userId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/about',
        name: 'about',
        builder: (_, __) => const AboutScreen(),
      ),
      GoRoute(
        path: '/admin',
        name: 'admin',
        builder: (_, __) => const AdminScreen(),
      ),
    ],
  );

  ref.onDispose(notifier.dispose);
  return router;
});

class _AuthChangeNotifier extends ChangeNotifier {
  void notify() => notifyListeners();
}

