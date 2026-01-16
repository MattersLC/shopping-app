import 'package:equatable/equatable.dart';

class ListMember extends Equatable {
  final String id;
  final String name;
  final String lastName;
  final String role;

  const ListMember({
    required this.id,
    required this.name,
    required this.lastName,
    required this.role,
  });

  @override
  List<Object?> get props => [id, name, lastName, role];
}
