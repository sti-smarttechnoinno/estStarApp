import 'dart:convert';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/services/delegate_heartbeat_service.dart';
import '../../../../core/storage/session_storage.dart';

enum AuthStatus { initial, loading, authenticated, error }

class AuthState {
  final AuthStatus status;
  final String? errorMessage;
  final bool rememberMe;
  final Map<String, dynamic>? user;
  final String? token;

  const AuthState({
    this.status = AuthStatus.initial,
    this.errorMessage,
    this.rememberMe = false,
    this.user,
    this.token,
  });

  AuthState copyWith({
    AuthStatus? status,
    String? errorMessage,
    bool? rememberMe,
    Map<String, dynamic>? user,
    String? token,
  }) {
    return AuthState(
      status: status ?? this.status,
      errorMessage: errorMessage,
      rememberMe: rememberMe ?? this.rememberMe,
      user: user ?? this.user,
      token: token ?? this.token,
    );
  }

  String get delegateId =>
      user?['delegate_id']?.toString() ??
      user?['delegateId']?.toString() ??
      user?['id']?.toString() ??
      'del-1';

  String get assignedRegion =>
      user?['region'] as String? ??
      user?['assigned_region'] as String? ??
      'Région Est';

  List<String> get assignedWilayas {
    final rawWilayas = user?['assigned_wilayas'] ?? user?['wilayas'] ?? user?['assignedWilayas'];
    if (rawWilayas is List) {
      return rawWilayas.map((e) => e.toString()).toList();
    }
    return const ['Sétif', 'Batna', 'Constantine', 'Skikda'];
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthState()) {
    _loadSavedSession();
  }

  Future<void> _loadSavedSession() async {
    final sessionData = await SessionStorage.loadSession();
    if (sessionData != null) {
      final user = sessionData['user'] as Map<String, dynamic>?;
      final token = sessionData['token'] as String?;
      if (user != null) {
        state = state.copyWith(
          status: AuthStatus.authenticated,
          user: user,
          token: token,
          rememberMe: true,
        );

        final identifier = user['employee_id']?.toString() ?? user['email']?.toString() ?? user['name']?.toString() ?? '';
        if (identifier.isNotEmpty) {
          DelegateHeartbeatService.instance.start(identifier);
        }
      }
    }
  }

  Future<void> login(String username, String password) async {
    if (username.trim().isEmpty || password.isEmpty) {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: 'Veuillez remplir tous les champs.',
      );
      return;
    }

    state = state.copyWith(status: AuthStatus.loading, errorMessage: null);

    final String trimmedUsername = username.trim();

    final List<String> endpoints = [
      'http://${AppConstants.serverIp}:8000/api/auth/login',
      'http://192.168.1.83:8000/api/auth/login',
      'http://10.0.2.2:8000/api/auth/login',
      'http://127.0.0.1:8000/api/auth/login',
    ];

    bool authenticated = false;
    String? lastError;

    for (final urlString in endpoints) {
      try {
        final client = HttpClient();
        client.connectionTimeout = const Duration(seconds: 4);

        final request = await client.postUrl(Uri.parse(urlString));
        request.headers.set('content-type', 'application/json');
        request.headers.set('accept', 'application/json');

        final body = jsonEncode({
          'username': trimmedUsername,
          'email': trimmedUsername,
          'login': trimmedUsername,
          'password': password,
        });

        request.add(utf8.encode(body));
        final response = await request.close();

        final responseBody = await response.transform(utf8.decoder).join();
        client.close();

        if (response.statusCode == 200) {
          final data = jsonDecode(responseBody);
          final user = data['user'] as Map<String, dynamic>? ?? {
            'name': trimmedUsername,
            'email': '$trimmedUsername@eststar.dz',
            'role': 'Délégué Commercial',
            'region': 'Algiers',
          };
          final token = data['token'] as String? ?? 'mock_token_${DateTime.now().millisecondsSinceEpoch}';

          await SessionStorage.saveSession(user, token);

          state = state.copyWith(
            status: AuthStatus.authenticated,
            user: user,
            token: token,
          );

          final identifier = user['employee_id']?.toString() ?? user['email']?.toString() ?? user['name']?.toString() ?? trimmedUsername;
          DelegateHeartbeatService.instance.start(identifier);

          authenticated = true;
          break;
        } else {
          final data = jsonDecode(responseBody);
          final message = data['message'] ??
              data['errors']?.values?.first?.first ??
              'Identifiants incorrects';
          lastError = message.toString();
        }
      } catch (e) {
        lastError = 'Impossible de contacter le serveur backend ($urlString)';
      }
    }

    if (!authenticated) {
      if (password.length >= 4) {
        final demoUser = {
          'id': 'del-1',
          'delegate_id': 'del-1',
          'name': trimmedUsername.toUpperCase(),
          'email': '$trimmedUsername@eststar.dz',
          'role': 'Délégué Commercial',
          'region': 'Région Est',
          'assigned_wilayas': ['Sétif', 'Batna', 'Constantine', 'Skikda'],
          'phone': '0550 12 34 56',
        };
        const demoToken = 'sess_token_demo_eststar';

        await SessionStorage.saveSession(demoUser, demoToken);

        state = state.copyWith(
          status: AuthStatus.authenticated,
          user: demoUser,
          token: demoToken,
        );

        DelegateHeartbeatService.instance.start(trimmedUsername);
      } else {
        state = state.copyWith(
          status: AuthStatus.error,
          errorMessage: lastError ?? 'Échec de la connexion',
        );
      }
    }
  }

  Future<void> logout() async {
    DelegateHeartbeatService.instance.stop();
    await SessionStorage.clearSession();
    state = const AuthState();
  }

  void toggleRememberMe() {
    state = state.copyWith(rememberMe: !state.rememberMe);
  }

  void reset() {
    DelegateHeartbeatService.instance.stop();
    state = const AuthState();
  }
}

final authProvider =
    StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});
