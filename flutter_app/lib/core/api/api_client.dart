/// The authenticated user information needed by the local UI.
///
/// Passwords and access tokens never belong to this object.
class AuthUser {
  const AuthUser({
    required this.id,
    required this.email,
    required this.name,
    this.role = 'coach',
    this.teamId,
  });

  final String id;
  final String email;
  final String name;
  final String role;
  final String? teamId;
}

/// A sign-up can require email confirmation before a session is available.
class AuthRegistrationResult {
  const AuthRegistrationResult({
    this.user,
    this.requiresEmailConfirmation = false,
  });

  final AuthUser? user;
  final bool requiresEmailConfirmation;
}

class AuthApiException implements Exception {
  const AuthApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Backend contract used by the app state and the authentication screens.
abstract interface class ApiClient {
  Future<AuthUser> login({
    required String email,
    required String password,
  });

  Future<AuthRegistrationResult> register({
    required String name,
    required String email,
    required String password,
    required String role,
    String? teamId,
  });

  /// Returns the restored user, or null when there is no saved session.
  Future<AuthUser?> me();

  Future<void> logout();

  /// Emits the current user whenever the backend auth session changes.
  Stream<AuthUser?> get authStateChanges;
}

/// Keeps the app usable for local UI development without credentials.
/// Real authentication attempts fail explicitly instead of using demo users.
class UnconfiguredApiClient implements ApiClient {
  const UnconfiguredApiClient({
    this.message =
        'Authentication is not configured. Add SUPABASE_URL and SUPABASE_ANON_KEY.',
  });

  final String message;

  @override
  Future<AuthUser> login({
    required String email,
    required String password,
  }) async {
    throw AuthApiException(message);
  }

  @override
  Future<AuthRegistrationResult> register({
    required String name,
    required String email,
    required String password,
    required String role,
    String? teamId,
  }) async {
    throw AuthApiException(message);
  }

  @override
  Future<AuthUser?> me() async {
    throw AuthApiException(message);
  }

  @override
  Future<void> logout() async {
    // Local UI logout must still work when no backend is configured.
  }

  @override
  Stream<AuthUser?> get authStateChanges => Stream<AuthUser?>.empty();
}

/// Converts backend errors to stable, localizable UI messages.
String authErrorMessage(Object error) {
  if (error is AuthApiException) return error.message;

  final message = error.toString().toLowerCase();
  if (message.contains('invalid login') ||
      message.contains('invalid credentials')) {
    return 'Invalid login credentials';
  }
  if (message.contains('email not confirmed')) return 'Email not confirmed';
  if (message.contains('already registered') ||
      message.contains('already exists')) {
    return 'User already registered';
  }
  if (message.contains('at least 6 characters')) {
    return 'Password should be at least 6 characters';
  }
  return 'Authentication failed. Please try again.';
}
