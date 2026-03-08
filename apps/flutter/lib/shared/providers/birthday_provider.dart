import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/content.dart';
import '../../core/network/api_service.dart';

/// Provider for upcoming birthdays (next N days)
final upcomingBirthdaysProvider = FutureProvider.autoDispose.family<List<Map<String, dynamic>>, int>((ref, days) {
  return ref.read(apiServiceProvider).getUpcomingBirthdays(days: days);
});

/// Provider for today's birthdays
final todayBirthdaysProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) {
  return ref.read(apiServiceProvider).getUpcomingBirthdays(days: 0);
});

/// Provider for birthday calendar by month
final birthdayCalendarProvider = FutureProvider.autoDispose.family<List<Map<String, dynamic>>, int>((ref, month) {
  return ref.read(apiServiceProvider).getBirthdayCalendar(month);
});
