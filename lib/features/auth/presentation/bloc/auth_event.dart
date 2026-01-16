import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object> get props => [];
}

class AppStarted extends AuthEvent {}

class LoginRequested extends AuthEvent {
  final String email;
  final String password;
  const LoginRequested(this.email, this.password);
  @override
  List<Object> get props => [email, password];
}

class RegisterSubmitted extends AuthEvent {
  final String name;
  final String lastName;
  final String email;
  final String password;

  const RegisterSubmitted({
    required this.name,
    required this.lastName,
    required this.email,
    required this.password,
  });

  @override
  List<Object> get props => [name, lastName, email, password];
}

class LogoutRequested extends AuthEvent {}
