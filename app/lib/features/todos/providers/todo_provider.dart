import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/todo_model.dart';
import '../data/todo_repository.dart';

class TodoListNotifier extends AsyncNotifier<List<Todo>> {
  @override
  Future<List<Todo>> build() => ref.read(todoRepositoryProvider).fetchAll();

  Future<void> addTodo(String title) async {
    final repo = ref.read(todoRepositoryProvider);
    final newTodo = await repo.create(title);
    state = AsyncData([newTodo, ...?state.valueOrNull]);
  }

  Future<void> toggleTodo(String id, bool completed) async {
    final repo = ref.read(todoRepositoryProvider);
    final updated = await repo.update(id, completed: completed);
    state = AsyncData(
      state.requireValue.map((t) => t.id == id ? updated : t).toList(),
    );
  }

  Future<void> deleteTodo(String id) async {
    await ref.read(todoRepositoryProvider).delete(id);
    state = AsyncData(
      state.requireValue.where((t) => t.id != id).toList(),
    );
  }
}

final todoListProvider = AsyncNotifierProvider<TodoListNotifier, List<Todo>>(TodoListNotifier.new);
