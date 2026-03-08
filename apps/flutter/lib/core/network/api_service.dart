import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_client.dart';
import '../../shared/models/content.dart';

/// Central API service — all HTTP calls in one place
class ApiService {
  ApiService(this._dio);
  final Dio _dio;

  // ── Auth ─────────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> login(String username, String password) async {
    final r = await _dio.post('/auth/login',
        data: {'username': username, 'password': password});
    return r.data['data'] as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> register({
    required String username,
    required String password,
    required String nickname,
    required String inviteCode,
  }) async {
    final r = await _dio.post('/auth/register', data: {
      'username': username,
      'password': password,
      'nickname': nickname,
      'inviteCode': inviteCode,
    });
    return r.data['data'] as Map<String, dynamic>;
  }

  Future<bool> validateInviteCode(String code) async {
    final r = await _dio.get('/invite-codes/validate/$code');
    return (r.data['data'] as Map<String, dynamic>)['valid'] as bool;
  }

  // ── Users ─────────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> getMe() async {
    final r = await _dio.get('/users/me');
    return r.data['data'] as Map<String, dynamic>;
  }

  Future<void> updateProfile(Map<String, dynamic> data) async {
    await _dio.patch('/users/me', data: data);
  }

  Future<Map<String, dynamic>> getUserById(int id) async {
    final r = await _dio.get('/users/$id');
    return r.data['data'] as Map<String, dynamic>;
  }

  // ── Home ──────────────────────────────────────────────────────────────────

  Future<List<Announcement>> getAnnouncements({int limit = 10}) async {
    final r = await _dio
        .get('/home/announcements', queryParameters: {'limit': limit});
    final list = r.data['data'] as List;
    return list
        .map((e) => Announcement.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<DailyRecommendation>> getTodayRecommendations() async {
    final r = await _dio.get('/home/recommendations/today');
    final list = r.data['data'] as List;
    return list
        .map((e) => DailyRecommendation.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> createAnnouncement(String title, String content,
      {bool isPinned = false, DateTime? expiresAt}) async {
    await _dio.post('/home/announcements', data: {
      'title': title,
      'content': content,
      'isPinned': isPinned,
      if (expiresAt != null) 'expiresAt': expiresAt.toIso8601String(),
    });
  }

  // ── Birthday ──────────────────────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> getUpcomingBirthdays(
      {int days = 30}) async {
    final r =
        await _dio.get('/birthdays/upcoming', queryParameters: {'days': days});
    return List<Map<String, dynamic>>.from(r.data['data'] as List);
  }

  Future<List<Map<String, dynamic>>> getBirthdayCalendar(int month) async {
    final r = await _dio
        .get('/birthdays/calendar', queryParameters: {'month': month});
    return List<Map<String, dynamic>>.from(r.data['data'] as List);
  }

  Future<void> sendBirthdayWish(int userId, String content,
      {bool isAnonymous = false}) async {
    await _dio.post('/birthdays/$userId/wishes',
        data: {'content': content, 'isAnonymous': isAnonymous});
  }

  // ── Diary ─────────────────────────────────────────────────────────────────

  Future<PagedData<ClassDiary>> getDiaries(
      {int page = 1, int pageSize = 20, String? keyword}) async {
    final r = await _dio.get('/diaries', queryParameters: {
      'page': page,
      'pageSize': pageSize,
      if (keyword != null) 'keyword': keyword,
    });
    return PagedData.fromJson(
      r.data['data'] as Map<String, dynamic>,
      (e) => ClassDiary.fromJson(e),
    );
  }

  Future<ClassDiary> getDiary(int id) async {
    final r = await _dio.get('/diaries/$id');
    return ClassDiary.fromJson(r.data['data'] as Map<String, dynamic>);
  }

  Future<int> createDiary(Map<String, dynamic> data) async {
    final r = await _dio.post('/diaries', data: data);
    return (r.data['data'] as Map<String, dynamic>)['id'] as int;
  }

  Future<void> addDiaryFloor(int diaryId, String content) async {
    await _dio.post('/diaries/$diaryId/floors', data: {'content': content});
  }

  Future<void> deleteDiaryFloor(int diaryId, int floorId) async =>
      _dio.delete('/diaries/$diaryId/floors/$floorId');

  Future<void> deleteDiary(int id) async => _dio.delete('/diaries/$id');

  // ── Tree Hole ─────────────────────────────────────────────────────────────

  Future<PagedData<TreeHolePost>> getTreeHole(
      {int page = 1, int pageSize = 20}) async {
    final r = await _dio.get('/tree-hole',
        queryParameters: {'page': page, 'pageSize': pageSize});
    return PagedData.fromJson(
      r.data['data'] as Map<String, dynamic>,
      (e) => TreeHolePost.fromJson(e),
    );
  }

  Future<void> createTreeHolePost(String content,
      {bool isAnonymous = true}) async {
    await _dio.post('/tree-hole',
        data: {'content': content, 'isAnonymous': isAnonymous});
  }

  Future<void> deleteTreeHolePost(int id) async =>
      _dio.delete('/tree-hole/$id');

  // ── Discussion ────────────────────────────────────────────────────────────

  Future<PagedData<Discussion>> getDiscussions(
      {int page = 1, int pageSize = 20, String? tag}) async {
    final r = await _dio.get('/discussions', queryParameters: {
      'page': page,
      'pageSize': pageSize,
      if (tag != null) 'tag': tag,
    });
    return PagedData.fromJson(
      r.data['data'] as Map<String, dynamic>,
      (e) => Discussion.fromJson(e),
    );
  }

  Future<Discussion> getDiscussion(int id) async {
    final r = await _dio.get('/discussions/$id');
    return Discussion.fromJson(r.data['data'] as Map<String, dynamic>);
  }

  Future<void> createDiscussion(String title, String content,
      {List<String>? tags}) async {
    await _dio.post('/discussions', data: {
      'title': title,
      'content': content,
      if (tags != null) 'tags': tags,
    });
  }

  Future<void> deleteDiscussion(int id) async =>
      _dio.delete('/discussions/$id');

  // ── Activity ──────────────────────────────────────────────────────────────

  Future<PagedData<Activity>> getActivities(
      {int page = 1, int pageSize = 20, String? type, String? status}) async {
    final r = await _dio.get('/activities', queryParameters: {
      'page': page,
      'pageSize': pageSize,
      if (type != null) 'type': type,
      if (status != null) 'status': status,
    });
    return PagedData.fromJson(
      r.data['data'] as Map<String, dynamic>,
      (e) => Activity.fromJson(e),
    );
  }

  Future<void> joinActivity(int id) async {
    await _dio.post('/activities/$id/join', data: {});
  }

  Future<void> leaveActivity(int id) async {
    await _dio.post('/activities/$id/leave', data: {});
  }

  Future<void> createActivity(Map<String, dynamic> data) async {
    await _dio.post('/activities', data: data);
  }

  Future<void> cancelActivity(int id) async =>
      _dio.post('/activities/$id/cancel', data: {});

  Future<Activity> getActivity(int id) async {
    final r = await _dio.get('/activities/$id');
    return Activity.fromJson(r.data['data'] as Map<String, dynamic>);
  }

  Future<List<Map<String, dynamic>>> getActivityParticipants(int id) async {
    final r = await _dio.get('/activities/$id/participants');
    return List<Map<String, dynamic>>.from(r.data['data'] as List);
  }

  // ── Culture ───────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>?> getCulture() async {
    final r = await _dio.get('/culture');
    return r.data['data'] as Map<String, dynamic>?;
  }

  Future<void> updateCulture(Map<String, dynamic> data) async {
    await _dio.patch('/culture', data: data);
  }

  // ── Interactions ─────────────────────────────────────────────────────────

  Future<List<Comment>> getComments(String targetType, int targetId) async {
    final r = await _dio.get('/interactions/comments', queryParameters: {
      'targetType': targetType,
      'targetId': targetId,
    });
    final list = r.data['data'] as List;
    return list
        .map((e) => Comment.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> addComment(String targetType, int targetId, String content,
      {int? parentId, bool isAnonymous = false}) async {
    await _dio.post('/interactions/comments', data: {
      'targetType': targetType,
      '${targetType.toLowerCase().replaceAll('_', '')}Id': targetId,
      'content': content,
      if (parentId != null) 'parentId': parentId,
      'isAnonymous': isAnonymous,
    });
  }

  Future<void> like(String targetType, int targetId) async {
    final field = _likeField(targetType);
    await _dio.post('/interactions/like',
        data: {'targetType': targetType, field: targetId});
  }

  Future<void> unlike(String targetType, int targetId) async {
    final field = _likeField(targetType);
    await _dio.delete('/interactions/like',
        data: {'targetType': targetType, field: targetId});
  }

  String _likeField(String targetType) => switch (targetType) {
        'FLOOR' => 'floorId',
        'TREE_HOLE' => 'treeHoleId',
        'DISCUSSION' => 'discussionId',
        'ACTIVITY' => 'activityId',
        _ => 'floorId',
      };

  // ── Reports ───────────────────────────────────────────────────────────────

  Future<void> createReport({
    required String targetType,
    required int targetId,
    required String reason,
    String? description,
  }) async {
    await _dio.post('/reports', data: {
      'targetType': targetType,
      'targetId': targetId,
      'reason': reason,
      if (description != null) 'description': description,
    });
  }

  // ── User Stats ────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> getUserStats() async {
    final r = await _dio.get('/users/me/stats');
    return r.data['data'] as Map<String, dynamic>;
  }

  // ── Admin ─────────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> getPendingSummary() async {
    final r = await _dio.get('/admin/pending-summary');
    return r.data['data'] as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getAdminStats() async {
    final r = await _dio.get('/admin/stats');
    return r.data['data'] as Map<String, dynamic>;
  }

  Future<PagedData<Map<String, dynamic>>> getAuditLogs(
      {int page = 1, int pageSize = 20}) async {
    final r = await _dio.get('/admin/audit-logs',
        queryParameters: {'page': page, 'pageSize': pageSize});
    return PagedData.fromJson(r.data['data'] as Map<String, dynamic>, (e) => e);
  }

  Future<PagedData<Map<String, dynamic>>> getMembers(
      {int page = 1, int pageSize = 50, String? keyword}) async {
    final r = await _dio.get('/users/members', queryParameters: {
      'page': page,
      'pageSize': pageSize,
      if (keyword != null) 'keyword': keyword,
    });
    return PagedData.fromJson(r.data['data'] as Map<String, dynamic>, (e) => e);
  }

  Future<PagedData<Map<String, dynamic>>> getUsers(
      {int page = 1, int pageSize = 20, String? keyword}) async {
    final r = await _dio.get('/users', queryParameters: {
      'page': page,
      'pageSize': pageSize,
      if (keyword != null) 'keyword': keyword,
    });
    return PagedData.fromJson(r.data['data'] as Map<String, dynamic>, (e) => e);
  }

  Future<void> approveUser(int id) async => _dio.post('/users/$id/approve', data: {});
  Future<void> rejectUser(int id) async => _dio.post('/users/$id/reject', data: {});
  Future<void> banUser(int id) async => _dio.post('/users/$id/ban', data: {});
  Future<void> unbanUser(int id) async => _dio.post('/users/$id/unban', data: {});
  Future<void> setUserRole(int id, String role) async =>
      _dio.patch('/users/$id/role', data: {'role': role});

  Future<void> approveContent(String type, int id) async =>
      _dio.post('/${_typeToPath(type)}/$id/approve', data: {});
  Future<void> rejectContent(String type, int id, String reason) async =>
      _dio.post('/${_typeToPath(type)}/$id/reject', data: {'reason': reason});

  String _typeToPath(String type) => switch (type) {
        'DIARY' => 'diaries',
        'FLOOR' => 'diaries/floors',
        'TREE_HOLE' => 'tree-hole',
        'DISCUSSION' => 'discussions',
        _ => type.toLowerCase(),
      };

  Future<PagedData<Map<String, dynamic>>> getReports(
      {int page = 1, String? status}) async {
    final r = await _dio.get('/reports', queryParameters: {
      'page': page,
      if (status != null) 'status': status,
    });
    return PagedData.fromJson(r.data['data'] as Map<String, dynamic>, (e) => e);
  }

  Future<void> resolveReport(int id, {bool deleteContent = false}) async {
    await _dio
        .post('/reports/$id/resolve', data: {'deleteContent': deleteContent});
  }

  Future<void> dismissReport(int id) async => _dio.post('/reports/$id/dismiss', data: {});

  // ── Invite Codes ─────────────────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> createInviteCodes(
      {int count = 1, String? expiresAt}) async {
    final r = await _dio.post('/invite-codes', data: {
      'count': count,
      if (expiresAt != null) 'expiresAt': expiresAt,
    });
    return List<Map<String, dynamic>>.from(r.data['data'] as List);
  }

  Future<PagedData<Map<String, dynamic>>> getInviteCodes({int page = 1}) async {
    final r = await _dio.get('/invite-codes', queryParameters: {'page': page});
    return PagedData.fromJson(r.data['data'] as Map<String, dynamic>, (e) => e);
  }

  Future<void> deactivateInviteCode(int id) async =>
      _dio.delete('/invite-codes/$id');
}

final apiServiceProvider = Provider<ApiService>((ref) {
  final dio = ref.watch(dioProvider);
  return ApiService(dio);
});
