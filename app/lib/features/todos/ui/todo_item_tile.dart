import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/todo_model.dart';
import '../providers/todo_provider.dart';

class TodoItemTile extends ConsumerWidget {
  const TodoItemTile({super.key, required this.todo});
  final Todo todo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Dismissible(
      key: ValueKey(todo.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        color: Theme.of(context).colorScheme.errorContainer,
        child: Icon(Icons.delete, color: Theme.of(context).colorScheme.onErrorContainer),
      ),
      onDismissed: (_) => ref.read(todoListProvider.notifier).deleteTodo(todo.id),
      child: CheckboxListTile(
        value: todo.completed,
        onChanged: (v) => ref.read(todoListProvider.notifier).toggleTodo(todo.id, v ?? false),
        title: Text(
          todo.title,
          style: TextStyle(
            decoration: todo.completed ? TextDecoration.lineThrough : null,
            color: todo.completed ? Theme.of(context).disabledColor : null,
          ),
        ),
        controlAffinity: ListTileControlAffinity.leading,
      ),
    );
  }
}
