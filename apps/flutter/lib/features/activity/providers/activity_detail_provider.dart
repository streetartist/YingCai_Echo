import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/models/content.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_service.dart';

final activityDetailProvider =
    FutureProvider.autoDispose.family<Activity, int>((ref, id) {
  return ref.read(apiServiceProvider).getActivity(id);
});

final activityParticipantsProvider =
    FutureProvider.autoDispose.family<List<Map<String, dynamic>>, int>(
        (ref, id) {
  return ref.read(apiServiceProvider).getActivityParticipants(id);
});
