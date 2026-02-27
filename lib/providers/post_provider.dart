import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../data/mock_data.dart';
import '../models/post_model.dart';

class PostProvider extends ChangeNotifier {
  static const _uuid = Uuid();

  final List<PostModel> _posts = List<PostModel>.from(mockPosts);

  List<PostModel> get approvedPosts => List.unmodifiable(
        _posts
            .where((p) => p.status == PostStatus.approved)
            .toList()
          ..sort((a, b) => b.timestamp.compareTo(a.timestamp)),
      );

  List<PostModel> get pendingPosts => List.unmodifiable(
        _posts
            .where((p) => p.status == PostStatus.pending)
            .toList()
          ..sort((a, b) => b.timestamp.compareTo(a.timestamp)),
      );

  List<PostModel> postsByUser(String userId) => List.unmodifiable(
        _posts.where((p) => p.author.id == userId).toList()
          ..sort((a, b) => b.timestamp.compareTo(a.timestamp)),
      );

  Future<List<PostModel>> fetchApprovedPosts() async => approvedPosts;

  Future<List<PostModel>> fetchPendingPosts() async => pendingPosts;

  Future<List<PostModel>> getPostsByUser(String userId) async => postsByUser(userId);

  Future<PostModel> createPost(PostModel post) async {
    final created = post.copyWith(
      id: _uuid.v4(),
      status: post.author.isAdmin ? PostStatus.approved : PostStatus.pending,
      timestamp: DateTime.now(),
    );
    _posts.insert(0, created);
    notifyListeners();
    return created;
  }

  Future<void> removePost(String postId) async {
    _posts.removeWhere((p) => p.id == postId);
    notifyListeners();
  }

  Future<void> updatePostStatus(String postId, String newStatus) async {
    final idx = _posts.indexWhere((p) => p.id == postId);
    if (idx == -1) return;

    final normalized = newStatus.trim().toLowerCase();
    if (normalized == 'declined') {
      _posts.removeAt(idx);
      notifyListeners();
      return;
    }

    final status = PostStatus.values.firstWhere(
      (e) => e.name == normalized,
      orElse: () => PostStatus.pending,
    );
    _posts[idx] = _posts[idx].copyWith(status: status);
    notifyListeners();
  }
}
