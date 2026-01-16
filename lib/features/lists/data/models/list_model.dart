import '../../domain/entities/list_member.dart';
import '../../domain/entities/shopping_list.dart';
import '../../../items/data/models/item_model.dart';

class ListMemberModel extends ListMember {
  const ListMemberModel({
    required super.id,
    required super.name,
    required super.lastName,
    required super.role,
  });

  factory ListMemberModel.fromJson(Map<String, dynamic> json) {
    return ListMemberModel(
      id: json['id'] as String,
      name: json['name'] as String,
      lastName: json['lastName'] as String,
      role: json['role'] as String,
    );
  }
}

class ShoppingListModel extends ShoppingList {
  const ShoppingListModel({
    required super.id,
    required super.name,
    required super.createdAt,
    required super.inviteCode,
    required super.members,
    super.items,
    super.totalItemsCount,
    super.completedItemsCount,
  });

  factory ShoppingListModel.fromJson(Map<String, dynamic> json) {
    return ShoppingListModel(
      id: json['id'] as String,
      name: json['name'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      inviteCode: json['invitationCode'] as String? ?? "qwerty",
      members: (json['members'] as List<dynamic>?)
              ?.map((e) => ListMemberModel.fromJson(e))
              .toList() ??
          [],
      items: (json['items'] as List<dynamic>?)
              ?.map((e) => ItemModel.fromJson(e).copyWith(listId: json['id'] as String))
              .toList() ??
          [],
      totalItemsCount: json['totalItemsCount'] as int? ?? 0,
      completedItemsCount: json['completedItemsCount'] as int? ?? 0,
    );
  }
}
