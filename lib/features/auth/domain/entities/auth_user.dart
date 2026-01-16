import 'package:equatable/equatable.dart';

class AuthUser extends Equatable {
  final String id;
  final String email;
  final String name;
  final String lastName;

  const AuthUser({
    required this.id,
    required this.email,
    required this.name,
    required this.lastName,
  });

  @override
  List<Object?> get props => [id, email, name, lastName];
}
