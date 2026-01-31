import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:peanut/blocs/auth/auth_bloc.dart';
import 'package:peanut/blocs/auth/auth_event.dart';
import 'package:peanut/blocs/auth/auth_state.dart';
import 'package:peanut/repositories/auth_repository.dart';
import 'package:peanut/services/api_client.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  group('AuthBloc', () {
    late AuthRepository authRepository;

    setUp(() {
      authRepository = MockAuthRepository();
    });

    test('initial state is AuthInitial', () {
      expect(AuthBloc(authRepository: authRepository).state, AuthInitial());
    });

    blocTest<AuthBloc, AuthState>(
      'emits [Authenticated] when AppStarted is added and token exists',
      build: () {
        when(() => authRepository.getPersistentToken())
            .thenAnswer((_) async => {'token': 'valid_token', 'login': '123'});
        return AuthBloc(authRepository: authRepository);
      },
      act: (bloc) => bloc.add(AppStarted()),
      expect: () => [const Authenticated(login: '123', token: 'valid_token')],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [Unauthenticated] when AppStarted is added and token is missing',
      build: () {
        when(() => authRepository.getPersistentToken())
            .thenAnswer((_) async => {'token': null, 'login': null});
        return AuthBloc(authRepository: authRepository);
      },
      act: (bloc) => bloc.add(AppStarted()),
      expect: () => [Unauthenticated()],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, Authenticated] when LoginRequested matches valid credentials',
      build: () {
        when(() => authRepository.login(any(), any()))
            .thenAnswer((_) async => {'token': 'new_token', 'result': true});
        return AuthBloc(authRepository: authRepository);
      },
      act: (bloc) => bloc.add(const LoginRequested(login: 'user', password: 'pass')),
      expect: () => [
        AuthLoading(),
        const Authenticated(login: 'user', token: 'new_token'),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, AuthFailure] when LoginRequested fails',
      build: () {
        when(() => authRepository.login(any(), any()))
            .thenThrow(ApiException('Invalid credentials'));
        return AuthBloc(authRepository: authRepository);
      },
      act: (bloc) => bloc.add(const LoginRequested(login: 'bad', password: 'pass')),
      expect: () => [
        AuthLoading(),
        const AuthFailure(message: 'Invalid credentials'),
      ],
    );

     blocTest<AuthBloc, AuthState>(
      'emits [Unauthenticated] when LogoutRequested is added',
      build: () {
        when(() => authRepository.logout()).thenAnswer((_) async {});
        return AuthBloc(authRepository: authRepository);
      },
      act: (bloc) => bloc.add(LogoutRequested()),
      expect: () => [Unauthenticated()],
    );
  });
}
