import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:peanut/repositories/auth_repository.dart';
import 'package:peanut/blocs/auth/auth_event.dart';
import 'package:peanut/blocs/auth/auth_state.dart';
import 'package:peanut/services/api_client.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository authRepository;

  AuthBloc({required this.authRepository}) : super(AuthInitial()) {
    on<AppStarted>(_onAppStarted);
    on<LoginRequested>(_onLoginRequested);
    on<LogoutRequested>(_onLogoutRequested);
  }

  Future<void> _onAppStarted(AppStarted event, Emitter<AuthState> emit) async {
    try {
      final data = await authRepository.getPersistentToken();
      final token = data['token'];
      final login = data['login'];

      if (token != null && token.isNotEmpty && login != null && login.isNotEmpty) {
        // Optionally verify token validity here
        emit(Authenticated(login: login, token: token));
      } else {
        emit(Unauthenticated());
      }
    } catch (_) {
      emit(Unauthenticated());
    }
  }

  Future<void> _onLoginRequested(LoginRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final data = await authRepository.login(event.login, event.password);
      emit(Authenticated(login: event.login, token: data['token'].toString()));
    } on ApiException catch (e) {
      emit(AuthFailure(message: e.message ?? 'Authentication failed'));
    } catch (_) {
      emit(const AuthFailure(message: 'An unexpected error occurred'));
    }
  }

  Future<void> _onLogoutRequested(LogoutRequested event, Emitter<AuthState> emit) async {
    await authRepository.logout();
    emit(Unauthenticated());
  }
}
