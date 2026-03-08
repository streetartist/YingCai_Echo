import 'package:flutter/foundation.dart';

enum UserRole {
  member,
  classOfficer,
  adminL1,
  adminL2,
  superAdmin;

  String get displayName => switch (this) {
    member => '成员',
    classOfficer => '班委',
    adminL1 => '管理员',
    adminL2 => '高级管理员',
    superAdmin => '超级管理员',
  };

  bool get canPublishDirect => index >= classOfficer.index;
  bool get canReview => index >= adminL1.index;
  bool get canManageUsers => index >= adminL2.index;
  bool get canViewTreeHoleAuthor => index >= adminL2.index;
}

enum ApprovalStatus { pending, approved, rejected }

@immutable
class User {
  final int id;
  final String nickname;
  final String? avatarUrl;
  final UserRole role;
  final ApprovalStatus approvalStatus;
  final bool isActive;
  final UserProfile? profile;
  final DateTime createdAt;

  const User({
    required this.id,
    required this.nickname,
    this.avatarUrl,
    required this.role,
    required this.approvalStatus,
    required this.isActive,
    this.profile,
    required this.createdAt,
  });

  bool get isLoggedIn => true;
  bool get isPending => approvalStatus == ApprovalStatus.pending;
  bool get isApproved => approvalStatus == ApprovalStatus.approved;

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'] as int,
    nickname: json['nickname'] as String,
    avatarUrl: json['avatarUrl'] as String?,
    role: UserRole.values.firstWhere(
      (e) => e.name == _toCamelCase(json['role'] as String),
      orElse: () => UserRole.member,
    ),
    // 嵌套的 organizer/author 对象可能只有部分字段，用 nullable 安全读取
    approvalStatus: ApprovalStatus.values.firstWhere(
      (e) => e.name == (json['approvalStatus'] as String?)?.toLowerCase(),
      orElse: () => ApprovalStatus.approved,
    ),
    isActive: json['isActive'] as bool? ?? true,
    profile: json['profile'] != null
        ? UserProfile.fromJson(json['profile'] as Map<String, dynamic>)
        : null,
    createdAt: json['createdAt'] != null
        ? DateTime.parse(json['createdAt'] as String)
        : DateTime(2024),
  );

  User copyWith({
    String? nickname,
    String? avatarUrl,
    UserProfile? profile,
  }) => User(
    id: id,
    nickname: nickname ?? this.nickname,
    avatarUrl: avatarUrl ?? this.avatarUrl,
    role: role,
    approvalStatus: approvalStatus,
    isActive: isActive,
    profile: profile ?? this.profile,
    createdAt: createdAt,
  );
}

@immutable
class UserProfile {
  final int id;
  final int userId;
  final String? realName;
  final String? studentId;
  final String? major;
  final String? bio;
  final DateTime? birthday;
  final String? hometown;
  final List<String> tags;
  final List<TimelineEvent> timeline;

  const UserProfile({
    required this.id,
    required this.userId,
    this.realName,
    this.studentId,
    this.major,
    this.bio,
    this.birthday,
    this.hometown,
    this.tags = const [],
    this.timeline = const [],
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    id: json['id'] as int? ?? 0,
    userId: json['userId'] as int? ?? 0,
    realName: json['realName'] as String?,
    studentId: json['studentId'] as String?,
    major: json['major'] as String?,
    bio: json['bio'] as String?,
    birthday: json['birthday'] != null
        ? DateTime.tryParse(json['birthday'] as String)
        : null,
    hometown: json['hometown'] as String?,
    tags: json['tags'] != null
        ? List<String>.from(json['tags'] as List)
        : [],
    timeline: json['timeline'] != null
        ? (json['timeline'] as List)
            .map((e) => TimelineEvent.fromJson(e as Map<String, dynamic>))
            .toList()
        : [],
  );
}

@immutable
class TimelineEvent {
  final String title;
  final DateTime date;
  final String? description;

  const TimelineEvent({
    required this.title,
    required this.date,
    this.description,
  });

  factory TimelineEvent.fromJson(Map<String, dynamic> json) => TimelineEvent(
    title: json['title'] as String,
    date: DateTime.parse(json['date'] as String),
    description: json['description'] as String?,
  );
}

String _toCamelCase(String snake) {
  final parts = snake.split('_');
  return parts.first.toLowerCase() +
      parts.skip(1).map((p) => p[0].toUpperCase() + p.substring(1).toLowerCase()).join();
}
