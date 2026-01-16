import '../../domain/entities/shopping_item.dart';

class ItemModel extends ShoppingItem {
  const ItemModel({
    required super.id,
    required super.listId,
    required super.title,
    required super.quantity,
    super.notes,
    required super.status,
    super.boughtBy,
    super.boughtAt,
    super.preferredStoreKey,
    super.preferredStoreLabel,
    super.preferredBuyerUserId,
  });

  factory ItemModel.fromJson(Map<String, dynamic> json) {
    return ItemModel(
      id: json['id'],
      listId: json['listId'] ?? '',
      title: json['title'],
      quantity: json['quantity'] ?? 1,
      notes: json['notes'],
      status: ItemStatus.values.firstWhere(
        (e) => e.name.toUpperCase() == (json['status'] as String? ?? '').toUpperCase(),
        orElse: () => ItemStatus.pending,
      ),
      boughtBy: json['boughtBy'] as String?,
      boughtAt: json['boughtAt'] != null ? DateTime.parse(json['boughtAt']) : null,
      preferredStoreKey: json['preferredStoreKey'] as String?,
      preferredStoreLabel: json['preferredStoreLabel'] as String?,
      preferredBuyerUserId: json['preferredBuyerUserId'] as String?,
    );
  }

  @override
  ItemModel copyWith({
    String? listId,
    String? title,
    int? quantity,
    String? notes,
    ItemStatus? status,
    String? boughtBy,
    DateTime? boughtAt,
    String? preferredStoreKey,
    String? preferredStoreLabel,
    String? preferredBuyerUserId,
  }) {
    return ItemModel(
      id: id,
      listId: listId ?? this.listId,
      title: title ?? this.title,
      quantity: quantity ?? this.quantity,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      boughtBy: boughtBy ?? this.boughtBy,
      boughtAt: boughtAt ?? this.boughtAt,
      preferredStoreKey: preferredStoreKey ?? this.preferredStoreKey,
      preferredStoreLabel: preferredStoreLabel ?? this.preferredStoreLabel,
      preferredBuyerUserId: preferredBuyerUserId ?? this.preferredBuyerUserId,
    );
  }
}