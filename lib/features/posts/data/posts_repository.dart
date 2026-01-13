import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/network_manager.dart';
import '../../../core/storage/objectbox_models.dart';
import '../../../core/storage/objectbox_store.dart';
import '../../../shared/providers/storage_provider.dart';
import '../domain/post_entity.dart';

/// Provider for PostsRepository
final postsRepositoryProvider = Provider<PostsRepository>((ref) {
  final networkManager = ref.watch(networkManagerProvider);
  final objectBoxStore = ref.watch(objectBoxStoreProvider);
  return PostsRepository(networkManager, objectBoxStore);
});

/// Repository for Posts data operations
class PostsRepository {
  final NetworkManager _networkManager;
  final ObjectBoxStore _objectBoxStore;

  PostsRepository(this._networkManager, this._objectBoxStore);

  /// Fetch all posts from JSON Placeholder API with offline-first approach
  Future<List<Post>> getPosts() async {
    try {
      // Try to fetch from network
      final posts = await _networkManager.get(
        'https://jsonplaceholder.typicode.com/posts',
        parser: (data) => (data as List<dynamic>)
            .map((json) => Post.fromJson(json as Map<String, dynamic>))
            .toList(),
      );

      // Cache posts locally
      final postEntities = posts
          .map((post) => PostEntity.fromDomain(post))
          .toList();
      _objectBoxStore.savePosts(postEntities);

      return posts;
    } catch (e) {
      // Fall back to local cache if network fails
      try {
        final cachedPosts = _objectBoxStore.getAllPosts();
        return cachedPosts.map((entity) => entity.toDomain()).toList();
      } catch (cacheError) {
        // If both network and cache fail, rethrow original error
        rethrow;
      }
    }
  }

  /// Fetch a single post by ID
  Future<Post> getPost(int id) async {
    try {
      return await _networkManager.get(
        'https://jsonplaceholder.typicode.com/posts/$id',
        parser: (data) => Post.fromJson(data as Map<String, dynamic>),
      );
    } catch (e) {
      rethrow;
    }
  }

  /// Fetch posts by user ID
  Future<List<Post>> getPostsByUser(int userId) async {
    try {
      return await _networkManager.get(
        'https://jsonplaceholder.typicode.com/posts',
        queryParameters: {'userId': userId.toString()},
        parser: (data) => (data as List<dynamic>)
            .map((json) => Post.fromJson(json as Map<String, dynamic>))
            .toList(),
      );
    } catch (e) {
      rethrow;
    }
  }

  /// Create a new post (Note: JSON Placeholder doesn't actually create posts,
  /// but returns a mock response)
  Future<Post> createPost({
    required int userId,
    required String title,
    required String body,
  }) async {
    try {
      return await _networkManager.post(
        'https://jsonplaceholder.typicode.com/posts',
        data: {'userId': userId, 'title': title, 'body': body},
        parser: (data) => Post.fromJson(data as Map<String, dynamic>),
      );
    } catch (e) {
      rethrow;
    }
  }

  /// Update an existing post
  Future<Post> updatePost({
    required int id,
    required int userId,
    required String title,
    required String body,
  }) async {
    try {
      return await _networkManager.put(
        'https://jsonplaceholder.typicode.com/posts/$id',
        data: {'id': id, 'userId': userId, 'title': title, 'body': body},
        parser: (data) => Post.fromJson(data as Map<String, dynamic>),
      );
    } catch (e) {
      rethrow;
    }
  }

  /// Delete a post
  Future<void> deletePost(int id) async {
    try {
      await _networkManager.delete(
        'https://jsonplaceholder.typicode.com/posts/$id',
      );
    } catch (e) {
      rethrow;
    }
  }
}
