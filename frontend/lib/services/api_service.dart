import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user.dart';
import '../models/puzzle.dart';

class ApiService {
  static const String baseUrl = 'http://localhost:8000/api/v1';
  final Dio _dio = Dio(BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 30),
  ));
  final _storage = const FlutterSecureStorage();

  // Token管理
  Future<String?> getToken() async {
    return await _storage.read(key: 'access_token');
  }

  Future<void> setToken(String token) async {
    await _storage.write(key: 'access_token', value: token);
  }

  Future<void> clearToken() async {
    await _storage.delete(key: 'access_token');
  }

  // 添加token到请求头
  Future<void> _addAuthHeader() async {
    final token = await getToken();
    if (token != null) {
      _dio.options.headers['Authorization'] = 'Bearer $token';
    }
  }

  // 认证
  Future<String> login(String username, String password) async {
    final response = await _dio.post('/auth/login', data: {
      'username': username,
      'password': password,
    });
    final token = response.data['access_token'];
    await setToken(token);
    return token;
  }

  Future<void> register(String username, String email, String password) async {
    await _dio.post('/auth/register', data: {
      'username': username,
      'email': email,
      'password': password,
    });
  }

  Future<User> getCurrentUser() async {
    await _addAuthHeader();
    final response = await _dio.get('/auth/me');
    return User.fromJson(response.data);
  }

  // 谜题
  Future<List<Puzzle>> getPuzzles({String? category, int? difficulty}) async {
    final queryParams = <String, dynamic>{};
    if (category != null) queryParams['category'] = category;
    if (difficulty != null) queryParams['difficulty'] = difficulty;

    final response = await _dio.get('/puzzles/', queryParameters: queryParams);
    return (response.data as List)
        .map((json) => Puzzle.fromJson(json))
        .toList();
  }

  Future<PuzzleDetail> getPuzzleDetail(int puzzleId) async {
    await _addAuthHeader();
    final response = await _dio.get('/puzzles/$puzzleId');
    return PuzzleDetail.fromJson(response.data);
  }

  Future<void> startPuzzle(int puzzleId) async {
    await _addAuthHeader();
    await _dio.post('/puzzles/start/$puzzleId');
  }

  Future<AnswerResult> submitAnswer({
    required int puzzleId,
    required String answer,
    String? context,
  }) async {
    await _addAuthHeader();
    final response = await _dio.post('/puzzles/submit', data: {
      'puzzle_id': puzzleId,
      'answer': answer,
      if (context != null) 'question_context': context,
    });
    return AnswerResult.fromJson(response.data);
  }

  Future<String> getHint(int puzzleId, int hintIndex) async {
    await _addAuthHeader();
    final response = await _dio.post('/puzzles/hint', data: {
      'puzzle_id': puzzleId,
      'hint_index': hintIndex,
    });
    return response.data['hint'];
  }
}
