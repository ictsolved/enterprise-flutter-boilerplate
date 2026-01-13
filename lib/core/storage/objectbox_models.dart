// Import the domain entity to avoid circular imports
import '../../features/posts/domain/post_entity.dart';

import 'package:objectbox/objectbox.dart';

/// ObjectBox entity for Post data - used for offline storage
@Entity()
class PostEntity {
  @Id()
  int id = 0;

  int userId;
  String title;
  String body;

  // Sync metadata
  bool isSynced = false;
  DateTime? lastModified;
  DateTime? createdAt;

  PostEntity({
    this.id = 0,
    required this.userId,
    required this.title,
    required this.body,
    this.isSynced = false,
    this.lastModified,
    this.createdAt,
  });

  /// Convert from domain Post entity
  factory PostEntity.fromDomain(Post post) {
    return PostEntity(
      id: post.id,
      userId: post.userId,
      title: post.title,
      body: post.body,
      isSynced: true,
      lastModified: DateTime.now(),
      createdAt: DateTime.now(),
    );
  }

  /// Convert to domain Post entity
  Post toDomain() {
    return Post(id: id, userId: userId, title: title, body: body);
  }

  /// Create a copy with modified fields
  PostEntity copyWith({
    int? id,
    int? userId,
    String? title,
    String? body,
    bool? isSynced,
    DateTime? lastModified,
    DateTime? createdAt,
  }) {
    return PostEntity(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      body: body ?? this.body,
      isSynced: isSynced ?? this.isSynced,
      lastModified: lastModified ?? this.lastModified,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
