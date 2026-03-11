import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:todo/core/dio_client.dart';
import 'todo_model.dart';

class TodoRepository {
  TodoRepository(this._dio);
  final Dio _dio;

  Future<List<Todo>> fetchAll() async {
    final response = await _dio.get('/todos');
    return (response.data as List).map((e) => Todo.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Todo> create(String title) async {
    final response = await _dio.post('/todos', data: {'title': title});
    return Todo.fromJson(response.data as Map<String, dynamic>);
  }

  Future<Todo> update(String id, {bool? completed, String? title}) async {
    final response = await _dio.patch('/todos/$id', data: {
      if (completed != null) 'completed': completed,
      if (title != null) 'title': title,
    });
    return Todo.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> delete(String id) => _dio.delete('/todos/$id');
}

final todoRepositoryProvider = Provider<TodoRepository>(
  (ref) => TodoRepository(ref.watch(dioProvider)),
);
