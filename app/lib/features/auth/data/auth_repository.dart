import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:todo/core/dio_client.dart';
import 'package:todo/features/auth/data/user_model.dart';

class AuthRepository {
  AuthRepository(this._dio);
  final Dio _dio;

  Future<User> register(String username, String password) async {
    final response = await _dio.post('/auth/register', data: {
      'username': username,
      'password': password,
    });
    return User.fromJson(response.data['user'] as Map<String, dynamic>);
  }

  Future<void> login(String username, String password) async {
    final response = await _dio.post('/auth/login', data: {
      'username': username,
      'password': password,
    });
    await saveToken(response.data['token'] as String);
  }

  Future<void> logout() => deleteToken();
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(dioProvider)),
);
