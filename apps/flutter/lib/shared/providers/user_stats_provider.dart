import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_service.dart';

final userStatsProvider = FutureProvider.autoDispose<Map<String, dynamic>>((ref) {
  return ref.read(apiServiceProvider).getUserStats();
});
