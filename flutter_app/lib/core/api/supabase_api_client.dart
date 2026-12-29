import 'package:supabase_flutter/supabase_flutter.dart'
    hide AuthUser, AuthApiException;

import 'package:flutter_application_1/core/api/api_client.dart';

/// Supabase Auth + Postgres implementation of the app's authentication API.
class SupabaseApiClient implements ApiClient {
  SupabaseApiClient(this._client);

  final SupabaseClient _client;

  @override
  Future<AuthUser> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      final user = response.user;
      if (user == null) {
        throw const AuthApiException('Invalid login credentials');
      }
      return await _loadUser(user);
    } on AuthApiException {
      rethrow;
    } on AuthException catch (error) {
      throw _mapAuthError(error);
    }
  }

  @override
  Future<AuthRegistrationResult> register({
    required String name,
    required String email,
    required String password,
    required String role,
    String? teamId,
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email.trim(),
        password: password,
        data: <String, dynamic>{
          'name': name.trim(),
          'role': role,
          if (teamId != null && teamId.trim().isNotEmpty)
            'team_id': teamId.trim(),
        },
      );

      final user = response.user;
      if (user == null || response.session == null) {
        return const AuthRegistrationResult(requiresEmailConfirmation: true);
      }

      return AuthRegistrationResult(user: await _loadUser(user));
    } on AuthException catch (error) {
      throw _mapAuthError(error);
    }
  }

  @override
  Future<AuthUser?> me() async {
    final session = _client.auth.currentSession;
    final user = _client.auth.currentUser;
    if (session == null || user == null) return null;
    return await _loadUser(user);
  }

  @override
  Future<void> logout() async {
    try {
      await _client.auth.signOut();
    } on AuthException catch (error) {
      throw _mapAuthError(error);
    }
  }

  @override
  Stream<AuthUser?> get authStateChanges {
    return _client.auth.onAuthStateChange.map<AuthUser?>((change) {
      final user = change.session?.user;
      return user == null ? null : _userFromMetadata(user);
    });
  }

  Future<AuthUser> _loadUser(User user) async {
    var name = _metadata(user.userMetadata, 'name');
    var role = _metadata(user.userMetadata, 'role');
    var teamId = _metadata(user.userMetadata, 'team_id') ??
        _metadata(user.userMetadata, 'teamId');

    try {
      final profile = await _client
          .from('profiles')
          .select('name, role, team_id')
          .eq('id', user.id)
          .maybeSingle();
      if (profile != null) {
        name = _nonEmpty(profile['name']) ?? name;
        role = _nonEmpty(profile['role']) ?? role;
        teamId = _nonEmpty(profile['team_id']) ?? teamId;
      }
    } on PostgrestException {
      // Auth metadata remains usable until the SQL migration is applied.
    }

    return AuthUser(
      id: user.id,
      email: user.email ?? '',
      name: name ?? _fallbackName(user),
      role: role == 'admin' ? 'admin' : 'coach',
      teamId: teamId,
    );
  }

  AuthUser _userFromMetadata(User user) {
    final role = _metadata(user.userMetadata, 'role');
    return AuthUser(
      id: user.id,
      email: user.email ?? '',
      name: _metadata(user.userMetadata, 'name') ?? _fallbackName(user),
      role: role == 'admin' ? 'admin' : 'coach',
      teamId: _metadata(user.userMetadata, 'team_id') ??
          _metadata(user.userMetadata, 'teamId'),
    );
  }

  static String? _metadata(Map<String, dynamic>? metadata, String key) {
    return _nonEmpty(metadata?[key]);
  }

  static String? _nonEmpty(dynamic value) {
    if (value is! String) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static String _fallbackName(User user) {
    final email = user.email;
    if (email == null) return 'Tactix user';
    final separator = email.indexOf('@');
    if (separator <= 0) return 'Tactix user';
    return email.substring(0, separator);
  }

  static AuthApiException _mapAuthError(AuthException error) {
    final message = error.message;
    final normalized = message.toLowerCase();
    if (normalized.contains('invalid login') ||
        normalized.contains('invalid credentials')) {
      return const AuthApiException('Invalid login credentials');
    }
    if (normalized.contains('email not confirmed')) {
      return const AuthApiException('Email not confirmed');
    }
    if (normalized.contains('already registered') ||
        normalized.contains('already exists')) {
      return const AuthApiException('User already registered');
    }
    if (normalized.contains('at least 6 characters')) {
      return const AuthApiException(
        'Password should be at least 6 characters',
      );
    }
    return AuthApiException(
      message.isEmpty ? 'Authentication failed. Please try again.' : message,
    );
  }
}
