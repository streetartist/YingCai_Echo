import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/content.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_service.dart';

/// (page, type, status) — record 有值相等性，避免 Map family 的无限刷新问题
final activitiesProvider = FutureProvider.autoDispose
    .family<PagedData<Activity>, (int, String?, String?)>((ref, args) {
  final (page, type, status) = args;
  return ref.read(apiServiceProvider).getActivities(
    page: page,
    type: type,
    status: status,
  );
});

/// Provider for near-future activities (homepage preview)
final upcomingActivitiesProvider = FutureProvider.autoDispose<List<Activity>>((ref) async {
  final result = await ref.read(apiServiceProvider).getActivities(
    page: 1,
    pageSize: 3,
    status: 'OPEN',
  );
  return result.items;
});
