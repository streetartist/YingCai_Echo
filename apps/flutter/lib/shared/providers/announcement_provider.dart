import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/content.dart';
import '../../core/network/api_service.dart';

/// Provider for announcements from real API
final announcementsProvider = FutureProvider.autoDispose<List<Announcement>>((ref) {
  return ref.read(apiServiceProvider).getAnnouncements(limit: 10);
});

/// Provider for today's recommendations from real API
final todayRecommendationsProvider = FutureProvider.autoDispose<List<DailyRecommendation>>((ref) {
  return ref.read(apiServiceProvider).getTodayRecommendations();
});
