// flutter pub add dio
import 'package:dio/dio.dart';

class PostService {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'http://localhost:8080/api',
      connectTimeout: const Duration(seconds: 5),
      receiveTimeout: const Duration(seconds: 5),
      headers: {'Content-Type': 'application/json'},
    ),
  );
  PostService() {
    _dio.interceptors.add(
      LogInterceptor(requestBody: true, responseBody: true),
    );
  }
  Future<List<dynamic>> fecthPosts() async {
    try {
      final response = await _dio.get('/list');
      return response.data;
    } on DioException catch (e) {
      throw Exception('게시글 로드오류 : ${e.message}');
    }
  }

  Future<void> createPost(String title, String content) async {
    try {
      await _dio.post('/insert', data: {'title': title, 'content': content});
    } on DioException catch (e) {
      throw Exception('게시글 작성 오류 : ${e.message}');
    }
  }
}
