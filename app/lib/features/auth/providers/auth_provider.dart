import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:todo/core/dio_client.dart';
import '../../todos/providers/todo_provider.dart';
import '../data/auth_repository.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthState {
  const AuthState({this.status = AuthStatus.unknown});
  final AuthStatus status;
}

class AuthNotifier extends AsyncNotifier<AuthState> {
  @override
  Future<AuthState> build() async {
    final token = await readToken();
    if (token == null) return const AuthState(status: AuthStatus.unauthenticated);
    // Token exists — we trust it (JWT is stateless); the API will reject if expired.
    return const AuthState(status: AuthStatus.authenticated);
  }

  Future<void> login(String username, String password) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(authRepositoryProvider).login(username, password);
      ref.invalidate(todoListProvider);
      return const AuthState(status: AuthStatus.authenticated);
    });
  }

  Future<void> register(String username, String password) async {
    state = await AsyncValue.guard(() async {
      await ref.read(authRepositoryProvider).register(username, password);
      return const AuthState(status: AuthStatus.unauthenticated);
    });
  }

  Future<void> logout() async {
    await ref.read(authRepositoryProvider).logout();
    ref.invalidate(todoListProvider);
    state = const AsyncData(AuthState(status: AuthStatus.unauthenticated));
  }
}

final authProvider = AsyncNotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);
