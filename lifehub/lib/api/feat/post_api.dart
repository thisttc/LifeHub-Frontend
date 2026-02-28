import 'dart:convert';
import '../../models/post_model.dart';
import '../api_service.dart';
import '../../core/storage/token_storage.dart';
import 'package:http/http.dart' as http;

class PostApi {
  final ApiService _apiService = ApiService();

  Future<List<Post>> getPosts() async {
    final token = await TokenStorage.getToken();
    
    final response = await _apiService.get('/api/posts/' , token:token);

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);

      final List data = decoded is List ? decoded : decoded['data'];

      return data.map((e) => Post.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load posts');
    }
  }

  Future<void> createPost({
    required String caption,
    required String image_Url,
  }) async {
    final token = await TokenStorage.getToken();

    if (token == null) {
      throw Exception("User not logged in.");
    }

    final response = await http.post(
      Uri.parse('${ApiService.baseURL}/api/posts/'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'caption': caption, 'image_url': image_Url}),
    );

    if (response.statusCode != 201) {
      print("STATUS: ${response.statusCode}");
      print("BODY: ${response.body}");
      throw Exception("Create post failed");
    }
  }
  Future<bool> toggleLike(int postId) async {
    final token = await TokenStorage.getToken();
    if (token == null) throw Exception("User not logged in.");

    final response = await http.post(
      Uri.parse('${ApiService.baseURL}/api/posts/$postId/like'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      return decoded['liked'] ?? false; // คืนค่ากลับมาว่าตอนนี้สถานะคือ Liked (true) หรือ Unliked (false)
    } else {
      throw Exception("Toggle like failed");
    }
  }

  Future<void> addComment(int postId, String content) async {
    final token = await TokenStorage.getToken();
    if (token == null) throw Exception("User not logged in.");

    final response = await http.post(
      Uri.parse('${ApiService.baseURL}/api/posts/$postId/comments'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'content': content}),
    );

    if (response.statusCode != 201) {
      throw Exception("Failed to add comment");
    }
  }

  Future<List<dynamic>> getComments(int postId) async {
    final token = await TokenStorage.getToken();
    final headers = <String, String>{};
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }

    final response = await http.get(
      Uri.parse('${ApiService.baseURL}/api/posts/$postId/comments'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      return decoded['data'] ?? [];
    } else {
      throw Exception("Failed to load comments");
    }
  }

}
