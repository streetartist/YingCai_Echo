import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../shared/models/content.dart';
import '../../../shared/models/user.dart';
import '../../../core/network/api_service.dart';

part 'birthday_provider.g.dart';

@riverpod
Future<List<BirthdayUser>> todayBirthdays(Ref ref) async {
  final api = ref.read(apiServiceProvider);
  final data = await api.getUpcomingBirthdays(days: 0);
  return data.map((d) {
    final userJson = d['user'] as Map<String, dynamic>;
    return BirthdayUser(
      user: User(
        id: userJson['id'] as int,
        nickname: userJson['nickname'] as String,
        avatarUrl: userJson['avatarUrl'] as String?,
        role: UserRole.member,
        approvalStatus: ApprovalStatus.approved,
        isActive: true,
        createdAt: DateTime.now(),
      ),
      birthday: DateTime.now(),
      isToday: (d['daysUntil'] as int) == 0,
      isUpcoming: (d['daysUntil'] as int) <= 7,
    );
  }).toList();
}
