import 'package:flutter/foundation.dart';
import 'user.dart';

enum ContentStatus { draft, pendingReview, published, rejected, archived }

// ── Announcement ────────────────────────────────────────────────────────────

@immutable
class Announcement {
  final int id;
  final String title;
  final String content;
  final bool isPinned;
  final User author;
  final DateTime createdAt;
  final DateTime? expiresAt;

  const Announcement({
    required this.id,
    required this.title,
    required this.content,
    required this.isPinned,
    required this.author,
    required this.createdAt,
    this.expiresAt,
  });

  factory Announcement.fromJson(Map<String, dynamic> json) => Announcement(
    id: json['id'] as int,
    title: json['title'] as String,
    content: json['content'] as String,
    isPinned: json['isPinned'] as bool? ?? false,
    author: User.fromJson(json['author'] as Map<String, dynamic>),
    createdAt: DateTime.parse(json['createdAt'] as String),
    expiresAt: json['expiresAt'] != null
        ? DateTime.tryParse(json['expiresAt'] as String)
        : null,
  );
}

// ── Daily Recommendation ────────────────────────────────────────────────────

enum RecommendationType { problem, song, quote }

@immutable
class DailyRecommendation {
  final int id;
  final DateTime date;
  final RecommendationType type;
  final String title;
  final String content;
  final String? sourceUrl;

  const DailyRecommendation({
    required this.id,
    required this.date,
    required this.type,
    required this.title,
    required this.content,
    this.sourceUrl,
  });

  factory DailyRecommendation.fromJson(Map<String, dynamic> json) =>
      DailyRecommendation(
        id: json['id'] as int,
        date: DateTime.parse(json['date'] as String),
        type: RecommendationType.values.firstWhere(
          (e) => e.name.toUpperCase() == json['type'],
          orElse: () => RecommendationType.quote,
        ),
        title: json['title'] as String,
        content: json['content'] as String,
        sourceUrl: json['sourceUrl'] as String?,
      );
}

// ── ClassDiary ──────────────────────────────────────────────────────────────

enum DiaryStatus { open, closed, archived }

@immutable
class ClassDiary {
  final int id;
  final String title;
  final String? description;
  final User author;
  final DiaryStatus status;
  final ContentStatus contentStatus;
  final int floorCount;
  final int participantCount;
  final int viewCount;
  final List<DiaryFloor> floors;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ClassDiary({
    required this.id,
    required this.title,
    this.description,
    required this.author,
    required this.status,
    required this.contentStatus,
    required this.floorCount,
    required this.participantCount,
    required this.viewCount,
    this.floors = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  factory ClassDiary.fromJson(Map<String, dynamic> json) => ClassDiary(
    id: json['id'] as int,
    title: json['title'] as String,
    description: json['description'] as String?,
    author: User.fromJson((json['author'] ?? json['creator']) as Map<String, dynamic>),
    status: DiaryStatus.values.firstWhere(
      (e) => e.name.toUpperCase() == json['status'],
      orElse: () => DiaryStatus.open,
    ),
    contentStatus: ContentStatus.values.firstWhere(
      (e) => e.name == _camelize((json['contentStatus'] ?? json['approvalStatus'] ?? 'PUBLISHED') as String),
      orElse: () => ContentStatus.published,
    ),
    floorCount: json['floorCount'] as int? ?? 0,
    participantCount: json['participantCount'] as int? ?? 0,
    viewCount: json['viewCount'] as int? ?? 0,
    floors: json['floors'] != null
        ? (json['floors'] as List)
            .map((e) => DiaryFloor.fromJson(e as Map<String, dynamic>))
            .toList()
        : [],
    createdAt: DateTime.parse(json['createdAt'] as String),
    updatedAt: json['updatedAt'] != null
        ? DateTime.parse(json['updatedAt'] as String)
        : DateTime.parse(json['createdAt'] as String),
  );
}

@immutable
class DiaryFloor {
  final int id;
  final int diaryId;
  final int? floorNumber;
  final User author;
  final String content;
  final List<String> imageUrls;
  final ContentStatus status;
  final int likeCount;
  final bool isLiked;
  final DateTime createdAt;

  const DiaryFloor({
    required this.id,
    required this.diaryId,
    this.floorNumber,
    required this.author,
    required this.content,
    this.imageUrls = const [],
    required this.status,
    required this.likeCount,
    required this.isLiked,
    required this.createdAt,
  });

  factory DiaryFloor.fromJson(Map<String, dynamic> json) => DiaryFloor(
    id: json['id'] as int,
    diaryId: json['diaryId'] as int,
    floorNumber: json['floorNumber'] as int?,
    author: User.fromJson(json['author'] as Map<String, dynamic>),
    content: json['content'] as String,
    imageUrls: json['imageUrls'] != null
        ? List<String>.from(json['imageUrls'] as List)
        : [],
    status: ContentStatus.values.firstWhere(
      (e) => e.name == _camelize((json['status'] as String?) ?? 'PUBLISHED'),
      orElse: () => ContentStatus.published,
    ),
    likeCount: json['likeCount'] as int? ?? 0,
    isLiked: json['isLiked'] as bool? ?? false,
    createdAt: DateTime.parse(json['createdAt'] as String),
  );
}

// ── TreeHole ────────────────────────────────────────────────────────────────

@immutable
class TreeHolePost {
  final int id;
  final String content;
  final List<String> imageUrls;
  final bool isAnonymous;
  final String? authorName; // null if anonymous
  final String? authorAvatar;
  final ContentStatus status;
  final int likeCount;
  final int commentCount;
  final bool isLiked;
  final bool isOwner;
  final DateTime createdAt;

  const TreeHolePost({
    required this.id,
    required this.content,
    this.imageUrls = const [],
    required this.isAnonymous,
    this.authorName,
    this.authorAvatar,
    required this.status,
    required this.likeCount,
    required this.commentCount,
    required this.isLiked,
    required this.isOwner,
    required this.createdAt,
  });

  factory TreeHolePost.fromJson(Map<String, dynamic> json) {
    final author = json['author'] as Map<String, dynamic>?;
    final isAnon = json['isAnonymous'] as bool? ?? true;
    return TreeHolePost(
      id: json['id'] as int,
      content: json['content'] as String,
      imageUrls: json['imageUrls'] != null
          ? List<String>.from(json['imageUrls'] as List)
          : [],
      isAnonymous: isAnon,
      // 后端匿名时返回固定 ANONYMOUS_USER，非匿名时返回真实 author 对象
      authorName: author?['nickname'] as String?,
      authorAvatar: author?['avatarUrl'] as String?,
      status: ContentStatus.published,
      likeCount: json['likeCount'] as int? ?? 0,
      commentCount: json['commentCount'] as int? ?? 0,
      isLiked: json['isLiked'] as bool? ?? false,
      isOwner: json['isOwner'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}

// ── Discussion ──────────────────────────────────────────────────────────────

@immutable
class Discussion {
  final int id;
  final String title;
  final String content;
  final User author;
  final List<String> tags;
  final int likeCount;
  final int commentCount;
  final int viewCount;
  final bool isLiked;
  final ContentStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Discussion({
    required this.id,
    required this.title,
    required this.content,
    required this.author,
    this.tags = const [],
    required this.likeCount,
    required this.commentCount,
    required this.viewCount,
    required this.isLiked,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Discussion.fromJson(Map<String, dynamic> json) => Discussion(
    id: json['id'] as int,
    title: json['title'] as String,
    content: json['content'] as String,
    author: User.fromJson(json['author'] as Map<String, dynamic>),
    tags: json['tags'] != null
        ? List<String>.from(json['tags'] as List)
        : [],
    likeCount: json['likeCount'] as int? ?? 0,
    commentCount: json['commentCount'] as int? ?? 0,
    viewCount: json['viewCount'] as int? ?? 0,
    isLiked: json['isLiked'] as bool? ?? false,
    status: ContentStatus.values.firstWhere(
      (e) => e.name == _camelize((json['status'] as String?) ?? 'PUBLISHED'),
      orElse: () => ContentStatus.published,
    ),
    createdAt: DateTime.parse(json['createdAt'] as String),
    updatedAt: json['updatedAt'] != null
        ? DateTime.parse(json['updatedAt'] as String)
        : DateTime.parse(json['createdAt'] as String),
  );
}

// ── Activity ────────────────────────────────────────────────────────────────

enum ActivityType { meal, sport, running, study, other }
enum ActivityStatus { open, full, closed, cancelled }

@immutable
class Activity {
  final int id;
  final String title;
  final String description;
  final ActivityType type;
  final ActivityStatus status;
  final User organizer;
  final DateTime activityTime;
  final String location;
  final int maxParticipants;
  final int currentParticipants;
  final bool isJoined;
  final DateTime createdAt;

  const Activity({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.status,
    required this.organizer,
    required this.activityTime,
    required this.location,
    required this.maxParticipants,
    required this.currentParticipants,
    required this.isJoined,
    required this.createdAt,
  });

  bool get isFull => currentParticipants >= maxParticipants;
  bool get isOpen => status == ActivityStatus.open && !isFull;

  factory Activity.fromJson(Map<String, dynamic> json) => Activity(
    id: json['id'] as int,
    title: json['title'] as String,
    description: json['description'] as String,
    type: ActivityType.values.firstWhere(
      (e) => e.name.toUpperCase() == (json['type'] as String?)?.toUpperCase(),
      orElse: () => ActivityType.other,
    ),
    status: ActivityStatus.values.firstWhere(
      (e) => e.name.toUpperCase() == (json['status'] as String?)?.toUpperCase(),
      orElse: () => ActivityStatus.open,
    ),
    organizer: User.fromJson(json['organizer'] as Map<String, dynamic>),
    // 后端字段是 startTime
    activityTime: DateTime.parse(json['startTime'] as String),
    location: json['location'] as String? ?? '',
    maxParticipants: json['maxParticipants'] as int? ?? 0,
    // 后端字段是 currentCount
    currentParticipants: json['currentCount'] as int? ?? 0,
    isJoined: json['isJoined'] as bool? ?? false,
    createdAt: DateTime.parse(json['createdAt'] as String),
  );
}

// ── Comment ─────────────────────────────────────────────────────────────────

@immutable
class Comment {
  final int id;
  final User author;
  final String content;
  final int? parentId;
  final int likeCount;
  final bool isLiked;
  final List<Comment> replies;
  final DateTime createdAt;

  const Comment({
    required this.id,
    required this.author,
    required this.content,
    this.parentId,
    required this.likeCount,
    required this.isLiked,
    this.replies = const [],
    required this.createdAt,
  });

  factory Comment.fromJson(Map<String, dynamic> json) => Comment(
    id: json['id'] as int,
    author: User.fromJson(json['author'] as Map<String, dynamic>),
    content: json['content'] as String,
    parentId: json['parentId'] as int?,
    likeCount: json['likeCount'] as int? ?? 0,
    isLiked: json['isLiked'] as bool? ?? false,
    replies: json['replies'] != null
        ? (json['replies'] as List)
            .map((e) => Comment.fromJson(e as Map<String, dynamic>))
            .toList()
        : [],
    createdAt: DateTime.parse(json['createdAt'] as String),
  );
}

// ── Birthday ─────────────────────────────────────────────────────────────────

@immutable
class BirthdayWish {
  final int id;
  final String? senderName;
  final String? senderAvatar;
  final bool isAnonymous;
  final String content;
  final DateTime createdAt;

  const BirthdayWish({
    required this.id,
    this.senderName,
    this.senderAvatar,
    required this.isAnonymous,
    required this.content,
    required this.createdAt,
  });

  factory BirthdayWish.fromJson(Map<String, dynamic> json) => BirthdayWish(
    id: json['id'] as int,
    senderName: json['senderName'] as String?,
    senderAvatar: json['senderAvatar'] as String?,
    isAnonymous: json['isAnonymous'] as bool? ?? false,
    content: json['content'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
  );
}

@immutable
class BirthdayUser {
  final User user;
  final DateTime birthday;
  final bool isToday;
  final bool isUpcoming;

  const BirthdayUser({
    required this.user,
    required this.birthday,
    required this.isToday,
    required this.isUpcoming,
  });
}

String _camelize(String s) {
  final parts = s.split('_');
  return parts.first.toLowerCase() +
      parts.skip(1).map((p) => p[0].toUpperCase() + p.substring(1)).join();
}
