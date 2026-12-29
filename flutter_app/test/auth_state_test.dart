import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_1/core/api/api_client.dart';
import 'package:flutter_application_1/core/state/app_state.dart';

class FakeApiClient implements ApiClient {
  FakeApiClient({this.currentUser, this.registrationResult, this.loginError});

  AuthUser? currentUser;
  AuthRegistrationResult? registrationResult;
  Object? loginError;

  @override
  Stream<AuthUser?> get authStateChanges =>
      Stream<AuthUser?>.value(currentUser);

  @override
  Future<AuthUser?> me() async => currentUser;

  @override
  Future<AuthUser> login({
    required String email,
    required String password,
  }) async {
    final error = loginError;
    if (error != null) throw error;
    final user = AuthUser(
      id: 'user-1',
      email: email,
      name: 'Backend Coach',
    );
    currentUser = user;
    return user;
  }

  @override
  Future<AuthRegistrationResult> register({
    required String name,
    required String email,
    required String password,
    required String role,
    String? teamId,
  }) async {
    final result = registrationResult ??
        AuthRegistrationResult(
          user: AuthUser(id: 'user-1', email: email, name: name, role: role),
        );
    currentUser = result.user;
    return result;
  }

  @override
  Future<void> logout() async {
    currentUser = null;
  }
}

void main() {
  test('restores a backend session without storing auth tokens locally', () async {
    final client = FakeApiClient(
      currentUser: const AuthUser(
        id: 'user-1',
        email: 'coach@example.test',
        name: 'Restored Coach',
      ),
    );
    final state = TactixAppState(seedSamples: false);
    addTearDown(state.dispose);

    await state.attachAuth(client);

    expect(state.isAuthenticated, isTrue);
    expect(state.coachName, 'Restored Coach');
    expect(state.coachEmail, 'coach@example.test');
    expect(state.snapshot.toJson().containsKey('accessToken'), isFalse);
  });

  test('login and logout use the API and preserve local app data', () async {
    final client = FakeApiClient();
    final state = TactixAppState(seedSamples: false);
    addTearDown(state.dispose);
    await state.attachAuth(client);

    await state.login('coach@example.test', 'secret');
    expect(state.isAuthenticated, isTrue);
    expect(state.coachName, 'Backend Coach');

    final beforeLogout = state.snapshot.toJson();
    await state.logout();

    expect(state.isAuthenticated, isFalse);
    expect(state.snapshot.toJson(), beforeLogout);
  });

  test('email confirmation does not authenticate a new user', () async {
    final client = FakeApiClient(
      registrationResult: const AuthRegistrationResult(
        requiresEmailConfirmation: true,
      ),
    );
    final state = TactixAppState(seedSamples: false);
    addTearDown(state.dispose);
    await state.attachAuth(client);

    final result = await state.register(
      name: 'New Coach',
      email: 'new@example.test',
      password: 'secret',
      role: 'coach',
    );

    expect(result.requiresEmailConfirmation, isTrue);
    expect(state.isAuthenticated, isFalse);
  });

  test('failed login leaves the user logged out', () async {
    final client = FakeApiClient(
      loginError: const AuthApiException('Invalid login credentials'),
    );
    final state = TactixAppState(seedSamples: false);
    addTearDown(state.dispose);
    await state.attachAuth(client);

    await expectLater(
      state.login('coach@example.test', 'wrong'),
      throwsA(isA<AuthApiException>()),
    );
    expect(state.isAuthenticated, isFalse);
  });
}
