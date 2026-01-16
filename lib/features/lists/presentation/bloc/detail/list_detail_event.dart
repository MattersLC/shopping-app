import 'package:equatable/equatable.dart';
import 'package:shopping_list_app/features/items/domain/entities/shopping_item.dart';

abstract class ListDetailEvent extends Equatable {
  const ListDetailEvent();
  @override
  List<Object> get props => [];
}

class LoadListItems extends ListDetailEvent {
  final String listId;
  const LoadListItems(this.listId);
  @override
  List<Object> get props => [listId];
}

class ListUpdateReceived extends ListDetailEvent {
  final String listId;
  const ListUpdateReceived(this.listId);
  @override
  List<Object> get props => [listId];
}

class ToggleItemRequested extends ListDetailEvent {
  final String itemId;
  final ItemStatus status;
  const ToggleItemRequested(this.itemId, this.status);
  @override
  List<Object> get props => [itemId, status];
}

class QuickAddItemRequested extends ListDetailEvent {
  final String name;
  const QuickAddItemRequested(this.name);
  @override
  List<Object> get props => [name];
}
