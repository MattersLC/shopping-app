import 'package:equatable/equatable.dart';
import 'list_member.dart';
import '../../../../features/items/domain/entities/shopping_item.dart';

class ShoppingList extends Equatable {
  final String id;
  final String name;
  final DateTime createdAt;
  final String inviteCode;
  final List<ListMember> members;
  final List<ShoppingItem> items;
  
  // Progress info for UI
  final int totalItemsCount;
  final int completedItemsCount;

  const ShoppingList({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.inviteCode,
    this.members = const [],
    this.items = const [],
    this.totalItemsCount = 0,
    this.completedItemsCount = 0,
  });

  @override
  List<Object?> get props => [id, name, createdAt, inviteCode, members, items, totalItemsCount, completedItemsCount];
}
