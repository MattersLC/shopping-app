import 'package:equatable/equatable.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/result.dart';
import '../entities/shopping_item.dart';
import '../repositories/items_repository.dart';

class GetItemsUseCase implements UseCase<List<ShoppingItem>, String> {
  final ItemsRepository repository;
  GetItemsUseCase(this.repository);
  @override
  Future<Result<List<ShoppingItem>>> call(String listId) => repository.getItems(listId);
}

class AddItemUseCase implements UseCase<ShoppingItem, AddItemParams> {
  final ItemsRepository repository;
  AddItemUseCase(this.repository);
  @override
  Future<Result<ShoppingItem>> call(AddItemParams params) => 
      repository.addItem(
        params.listId, 
        params.title, 
        params.quantity, 
        params.status,
        params.preferredStoreKey,
        params.preferredStoreLabel,
        params.preferredBuyerUserId,
        params.note
      );
}

class AddItemParams extends Equatable {
  final String listId;
  final String title;
  final int quantity;
  final ItemStatus status;
  final String? preferredStoreKey;
  final String? preferredStoreLabel;
  final String? preferredBuyerUserId;
  final String? note;

  const AddItemParams({
    required this.listId, 
    required this.title, 
    this.quantity = 1, 
    this.preferredStoreKey, 
    this.preferredStoreLabel,
    this.preferredBuyerUserId,
    this.note,
    this.status = ItemStatus.pending,
  });

  @override
  List<Object?> get props => [listId, title, quantity, preferredStoreKey, preferredStoreLabel, preferredBuyerUserId, note, status];
}

class ToggleItemUseCase implements UseCase<ShoppingItem, ToggleItemParams> {
  final ItemsRepository repository;
  ToggleItemUseCase(this.repository);
  @override
  Future<Result<ShoppingItem>> call(ToggleItemParams params) => 
      repository.toggleBoughtStatus(params.listId, params.itemId, params.status);
}

class ToggleItemParams extends Equatable {
  final String listId;
  final String itemId;
  final ItemStatus status;
  const ToggleItemParams(this.listId, this.itemId, this.status);
  @override
  List<Object> get props => [listId, itemId, status];
}

class UpdateItemParams extends Equatable {
  final String listId;
  final String itemId;
  final ShoppingItem item;
  const UpdateItemParams(this.listId, this.itemId, this.item);
  @override
  List<Object> get props => [listId, itemId, item];
}

class UpdateItemUseCase implements UseCase<ShoppingItem, UpdateItemParams> {
  final ItemsRepository repository;
  UpdateItemUseCase(this.repository);
  @override
  Future<Result<ShoppingItem>> call(UpdateItemParams params) => repository.updateItem(params.listId, params.itemId, params.item);
}
