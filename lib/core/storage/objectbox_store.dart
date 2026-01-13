import 'package:objectbox/objectbox.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'objectbox_models.dart';
import '../../objectbox.g.dart' as obx;

/// ObjectBox store manager for offline persistence
class ObjectBoxStore {
  late final Store _store;

  // Boxes for entities
  late final Box<PostEntity> _postBox;

  bool _isInitialized = false;

  /// Initialize ObjectBox store
  static Future<ObjectBoxStore> create() async {
    final store = ObjectBoxStore();
    await store._init();
    return store;
  }

  Future<void> _init() async {
    if (_isInitialized) return;

    try {
      final dir = await getApplicationDocumentsDirectory();
      final storePath = path.join(dir.path, 'objectbox');

      _store = await obx.openStore(directory: storePath);

      // Initialize boxes
      _postBox = _store.box<PostEntity>();

      _isInitialized = true;
    } catch (e) {
      throw Exception('Failed to initialize ObjectBox store: $e');
    }
  }

  /// Close the store
  void close() {
    if (_isInitialized) {
      _store.close();
      _isInitialized = false;
    }
  }

  // Post operations

  /// Get all posts from local storage
  List<PostEntity> getAllPosts() {
    return _postBox.getAll();
  }

  /// Get post by ID
  PostEntity? getPost(int id) {
    return _postBox.get(id);
  }

  /// Get posts by user ID
  List<PostEntity> getPostsByUser(int userId) {
    final query = _postBox.query(obx.PostEntity_.userId.equals(userId)).build();
    return query.find();
  }

  /// Save a single post (insert or update)
  int savePost(PostEntity post) {
    return _postBox.put(post);
  }

  /// Save multiple posts
  List<int> savePosts(List<PostEntity> posts) {
    return _postBox.putMany(posts);
  }

  /// Delete post by ID
  bool deletePost(int id) {
    return _postBox.remove(id);
  }

  /// Delete multiple posts
  int deletePosts(List<int> ids) {
    return _postBox.removeMany(ids);
  }

  /// Delete all posts
  int deleteAllPosts() {
    return _postBox.removeAll();
  }

  /// Get posts that need to be synced (not synced yet)
  List<PostEntity> getUnsyncedPosts() {
    final query = _postBox
        .query(obx.PostEntity_.isSynced.equals(false))
        .build();
    return query.find();
  }

  /// Mark posts as synced
  void markPostsAsSynced(List<int> ids) {
    final posts = _postBox.getMany(ids);
    for (final post in posts) {
      if (post != null) {
        post.isSynced = true;
        post.lastModified = DateTime.now();
        _postBox.put(post);
      }
    }
  }

  /// Clear all data from the store
  void clearAllData() {
    _store.box<PostEntity>().removeAll();
    // Add other boxes here when more entities are added
  }

  /// Get store statistics
  Map<String, dynamic> getStats() {
    return {
      'postsCount': _postBox.count(),
      'unsyncedPostsCount': getUnsyncedPosts().length,
    };
  }
}
