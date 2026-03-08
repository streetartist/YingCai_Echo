import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_service.dart';

/// Provider for member list (accessible to all members)
final membersProvider = FutureProvider.autoDispose.family<Map<String, dynamic>, String?>((ref, keyword) async {
  final result = await ref.read(apiServiceProvider).getMembers(keyword: keyword);
  return {'items': result.items, 'total': result.total};
});


final pendingSummaryProvider = FutureProvider.autoDispose<Map<String, dynamic>>((ref) {
  return ref.read(apiServiceProvider).getPendingSummary();
});

/// Provider for admin statistics
final adminStatsProvider = FutureProvider.autoDispose<Map<String, dynamic>>((ref) {
  return ref.read(apiServiceProvider).getAdminStats();
});

/// Provider for user management list
final usersListProvider = FutureProvider.autoDispose.family<Map<String, dynamic>, int>((ref, page) async {
  final result = await ref.read(apiServiceProvider).getUsers(page: page);
  return {
    'items': result.items,
    'total': result.total,
    'hasMore': result.hasMore,
  };
});

/// Provider for report list
final reportsProvider = FutureProvider.autoDispose.family<Map<String, dynamic>, String?>((ref, status) async {
  final result = await ref.read(apiServiceProvider).getReports(status: status);
  return {
    'items': result.items,
    'total': result.total,
  };
});

/// Provider for invite codes list
final inviteCodesProvider = FutureProvider.autoDispose<Map<String, dynamic>>((ref) async {
  final result = await ref.read(apiServiceProvider).getInviteCodes();
  return {
    'items': result.items,
    'total': result.total,
  };
});
