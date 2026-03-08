import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/models/content.dart';
import '../../../core/network/api_service.dart';

/// Provider for a single discussion detail
final discussionDetailProvider =
    FutureProvider.autoDispose.family<Discussion, int>((ref, id) {
  return ref.read(apiServiceProvider).getDiscussion(id);
});

/// Provider for comments on a discussion
final discussionCommentsProvider =
    FutureProvider.autoDispose.family<List<Comment>, int>((ref, id) {
  return ref.read(apiServiceProvider).getComments('DISCUSSION', id);
});
