import 'package:equatable/equatable.dart';

enum ItemStatus {
  pending,
  bought,
  cancelled,
}

class ShoppingItem extends Equatable {
  final String id;
  final String listId;
  final String title;
  final int quantity;
  final String? notes;
  final ItemStatus status;
  //final bool isBought;
  final String? boughtBy; // User ID
  final DateTime? boughtAt;
  final String? preferredStoreKey;
  final String? preferredStoreLabel; 
  final String? preferredBuyerUserId;

  const ShoppingItem({
    required this.id,
    required this.listId,
    required this.title,
    this.quantity = 1,
    this.notes,
    this.status = ItemStatus.pending,
    //this.isBought = false,
    this.boughtBy,
    this.boughtAt,
    this.preferredStoreKey,
    this.preferredStoreLabel,
    this.preferredBuyerUserId,
  });

  @override
  List<Object?> get props => [
        id,
        listId,
        title,
        quantity,
        notes,
        status,
        //isBought,
        boughtBy,
        boughtAt,
        preferredStoreKey,
        preferredStoreLabel,
        preferredBuyerUserId,
      ];
      
  ShoppingItem copyWith({
    String? listId,
    String? title,
    int? quantity,
    String? notes,
    ItemStatus? status,
    //bool? isBought,
    String? boughtBy,
    DateTime? boughtAt,
    String? preferredStoreKey,
    String? preferredStoreLabel,
    String? preferredBuyerUserId,
  }) {
    return ShoppingItem(
      id: id,
      listId: listId ?? this.listId,
      title: title ?? this.title,
      quantity: quantity ?? this.quantity,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      //isBought: isBought ?? this.isBought,
      boughtBy: boughtBy ?? this.boughtBy,
      boughtAt: boughtAt ?? this.boughtAt,
      preferredStoreKey: preferredStoreKey ?? this.preferredStoreKey,
      preferredStoreLabel: preferredStoreLabel ?? this.preferredStoreLabel,
      preferredBuyerUserId: preferredBuyerUserId ?? this.preferredBuyerUserId,
    );
  }
}
