import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/content.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_service.dart';

/// Provider for paginated tree hole posts
final treeHoleProvider = FutureProvider.autoDispose.family<PagedData<TreeHolePost>, int>((ref, page) {
  return ref.read(apiServiceProvider).getTreeHole(page: page);
});
