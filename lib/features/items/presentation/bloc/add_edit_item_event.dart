part of 'add_edit_item_bloc.dart';

abstract class AddEditItemEvent extends Equatable {
  const AddEditItemEvent();

  @override
  List<Object?> get props => [];
}

class LoadAddEditData extends AddEditItemEvent {
  final String listId;
  const LoadAddEditData(this.listId);
  @override
  List<Object?> get props => [listId];
}

class AddItemSubmitted extends AddEditItemEvent {
  final String listId;
  final String title;
  final int quantity;
  final String? preferredStoreKey;
  final String? preferredStoreLabel;
  final String? preferredBuyerUserId;
  final String? note;

  const AddItemSubmitted({
    required this.listId,
    required this.title,
    required this.quantity,
    this.preferredStoreKey,
    this.preferredStoreLabel,
    this.preferredBuyerUserId,
    this.note,
  });

  @override
  List<Object?> get props => [listId, title, quantity, preferredStoreKey, preferredStoreLabel, preferredBuyerUserId, note];
}

class EditItemSubmitted extends AddEditItemEvent {
  final ShoppingItem item;

  const EditItemSubmitted(this.item);

  @override
  List<Object?> get props => [item];
}
