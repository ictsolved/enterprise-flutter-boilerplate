import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/posts_repository.dart';
import '../domain/post_entity.dart';

/// Provider for Posts state management
final postsProvider = NotifierProvider<PostsNotifier, AsyncValue<List<Post>>>(
  PostsNotifier.new,
);

/// Provider for a single post
final postProvider = FutureProvider.family<Post?, int>((ref, postId) async {
  final repository = ref.watch(postsRepositoryProvider);
  return repository.getPost(postId);
});

/// Provider for posts by user
final postsByUserProvider = FutureProvider.family<List<Post>, int>((
  ref,
  userId,
) async {
  final repository = ref.watch(postsRepositoryProvider);
  return repository.getPostsByUser(userId);
});

class PostsNotifier extends Notifier<AsyncValue<List<Post>>> {
  @override
  AsyncValue<List<Post>> build() {
    // Automatically load posts when provider is first accessed
    return const AsyncValue.loading();
  }

  /// Load all posts
  Future<void> loadPosts() async {
    state = const AsyncValue.loading();
    try {
      final repository = ref.read(postsRepositoryProvider);
      final posts = await repository.getPosts();
      state = AsyncValue.data(posts);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  /// Refresh posts
  Future<void> refreshPosts() async {
    await loadPosts();
  }

  /// Add a new post
  Future<void> addPost({
    required int userId,
    required String title,
    required String body,
  }) async {
    try {
      final repository = ref.read(postsRepositoryProvider);
      final newPost = await repository.createPost(
        userId: userId,
        title: title,
        body: body,
      );

      // Add to current list if loaded
      state.whenData((posts) {
        state = AsyncValue.data([newPost, ...posts]);
      });
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  /// Update an existing post
  Future<void> updatePost({
    required int id,
    required int userId,
    required String title,
    required String body,
  }) async {
    try {
      final repository = ref.read(postsRepositoryProvider);
      final updatedPost = await repository.updatePost(
        id: id,
        userId: userId,
        title: title,
        body: body,
      );

      // Update in current list if loaded
      state.whenData((posts) {
        final updatedPosts = posts.map((post) {
          return post.id == id ? updatedPost : post;
        }).toList();
        state = AsyncValue.data(updatedPosts);
      });
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  /// Delete a post
  Future<void> deletePost(int id) async {
    try {
      final repository = ref.read(postsRepositoryProvider);
      await repository.deletePost(id);

      // Remove from current list if loaded
      state.whenData((posts) {
        final updatedPosts = posts.where((post) => post.id != id).toList();
        state = AsyncValue.data(updatedPosts);
      });
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  /// Search posts by title
  void searchPosts(String query) {
    if (query.isEmpty) {
      loadPosts();
      return;
    }

    state.whenData((posts) {
      final filteredPosts = posts
          .where(
            (post) =>
                post.title.toLowerCase().contains(query.toLowerCase()) ||
                post.body.toLowerCase().contains(query.toLowerCase()),
          )
          .toList();
      state = AsyncValue.data(filteredPosts);
    });
  }

  /// Clear search and show all posts
  void clearSearch() {
    loadPosts();
  }
}
