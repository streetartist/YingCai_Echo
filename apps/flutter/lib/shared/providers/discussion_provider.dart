import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/content.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_service.dart';

/// (page, tag) — Dart record 有结构相等性，可作 family 键，避免 Map 的引用相等陷阱
typedef DiscussionParams = (int, String?);

/// Provider for paginated discussions
final discussionsProvider = FutureProvider.autoDispose.family<PagedData<Discussion>, DiscussionParams>((ref, params) {
  return ref.read(apiServiceProvider).getDiscussions(
    page: params.$1,
    tag: params.$2,
  );
});
