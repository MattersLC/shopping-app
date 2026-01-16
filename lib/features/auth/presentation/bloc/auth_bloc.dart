import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/error/failures.dart';
import '../../domain/usecases/get_current_user_usecase.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/register_usecase.dart';
import '../../domain/repositories/auth_repository.dart'; // For logout
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUseCase _loginUseCase;
  final RegisterUseCase _registerUseCase;
  final GetCurrentUserUseCase _getCurrentUserUseCase;
  final AuthRepository _authRepository; // Ideally should be a usecase too for logout

  AuthBloc({
    required LoginUseCase loginUseCase,
    required RegisterUseCase registerUseCase,
    required GetCurrentUserUseCase getCurrentUserUseCase,
    required AuthRepository authRepository,
  })  : _loginUseCase = loginUseCase,
        _registerUseCase = registerUseCase,
        _getCurrentUserUseCase = getCurrentUserUseCase,
        _authRepository = authRepository,
        super(const AuthState()) {
    on<AppStarted>(_onAppStarted);
    on<LoginRequested>(_onLoginRequested);
    on<RegisterSubmitted>(_onRegisterSubmitted);
    on<LogoutRequested>(_onLogoutRequested);
  }

  Future<void> _onAppStarted(AppStarted event, Emitter<AuthState> emit) async {
    final result = await _getCurrentUserUseCase(NoParams());
    if (result is Success) {
      final user = (result as Success).data;
      if (user != null) {
        emit(state.copyWith(status: AuthStatus.authenticated, user: user));
      } else {
        emit(state.copyWith(status: AuthStatus.unauthenticated));
      }
    } else {
      emit(state.copyWith(status: AuthStatus.unauthenticated));
    }
  }

  Future<void> _onLoginRequested(LoginRequested event, Emitter<AuthState> emit) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    final result = await _loginUseCase(LoginParams(email: event.email, password: event.password));
    
    if (result is Success) {
      emit(state.copyWith(
        isLoading: false, 
        status: AuthStatus.authenticated, 
        user: (result as Success).data
      ));
    } else {
      final failure = (result as FailureResult).failure;
      if (failure is UserNotFoundFailure) {
        emit(state.copyWith(
          isLoading: false, 
          errorMessage: "user_not_found" // Key for UI to detect
        ));
      } else {
        emit(state.copyWith(
          isLoading: false, 
          errorMessage: failure.message
        ));
      }
    }
  }

  Future<void> _onRegisterSubmitted(RegisterSubmitted event, Emitter<AuthState> emit) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    final result = await _registerUseCase(RegisterParams(
      name: event.name,
      lastName: event.lastName,
      email: event.email,
      password: event.password,
    ));
    
    if (result is Success) {
      emit(state.copyWith(
        isLoading: false, 
        status: AuthStatus.authenticated, 
        user: (result as Success).data
      ));
    } else {
      emit(state.copyWith(
        isLoading: false, 
        errorMessage: (result as FailureResult).failure.message
      ));
    }
  }

  Future<void> _onLogoutRequested(LogoutRequested event, Emitter<AuthState> emit) async {
    await _authRepository.logout();
    emit(state.copyWith(status: AuthStatus.unauthenticated, user: null));
  }
}
