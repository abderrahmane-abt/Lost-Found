import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/post_model.dart';

class PostProvider extends ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<List<PostModel>> fetchApprovedPosts() async {
    try {
      final data = await _supabase
          .from('posts')
          .select('*, author:profiles(*)') // Join with profiles table
          .eq('status', 'approved')
          .order('created_at', ascending: false);

      return data.map((item) => PostModel.fromJson(item)).toList();
    } catch (e) {
      // In a real app, you'd want to log this error.
      return [];
    }
  }

  Future<List<PostModel>> fetchPendingPosts() async {
    try {
      final data = await _supabase
          .from('posts')
          .select('*, author:profiles(*)')
          .eq('status', 'pending')
          .order('created_at', ascending: false);
      return data.map((item) => PostModel.fromJson(item)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<PostModel>> getPostsByUser(String userId) async {
    try {
      final data = await _supabase
          .from('posts')
          .select('*, author:profiles(*)')
          .eq('author_id', userId)
          .order('created_at', ascending: false);
      return data.map((item) => PostModel.fromJson(item)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> createPost(PostModel post) async {
    final userId = _supabase.auth.currentUser!.id;

    await _supabase.from('posts').insert({
      'author_id': userId,
      'title': post.title,
      'description': post.description,
      'type': post.type.name, // Assumes PostType is an enum with .name
      'location': '${post.floor} • ${post.room}',
      'image_url': post.imageUrl,
      'status': 'pending', // New posts are always pending by default
    });
  }

  Future<void> updatePostStatus(String postId, String newStatus) async {
    await _supabase.from('posts').update({'status': newStatus}).eq('id', postId);
    notifyListeners(); // Notify listeners to rebuild UIs like MyPostsScreen
  }
}
