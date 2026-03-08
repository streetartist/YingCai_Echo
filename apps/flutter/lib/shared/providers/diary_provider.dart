import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/content.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_service.dart';

/// Provider for paginated diaries
final diariesProvider = FutureProvider.autoDispose.family<PagedData<ClassDiary>, int>((ref, page) {
  return ref.read(apiServiceProvider).getDiaries(page: page);
});

/// Provider for a single diary detail
final diaryDetailProvider = FutureProvider.autoDispose.family<ClassDiary, int>((ref, id) {
  return ref.read(apiServiceProvider).getDiary(id);
});
