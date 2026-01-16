import '../../../../core/utils/result.dart';
import '../entities/shopping_item.dart';

abstract class ItemsRepository {
  Future<Result<List<ShoppingItem>>> getItems(String listId);
  Future<Result<ShoppingItem>> addItem(
    String listId, 
    String title, 
    int quantity, 
    ItemStatus status,
    String? preferredStoreKey, 
    String? preferredStoreLabel,
    String? preferredBuyerUserId,
    String? note
  );
  Future<Result<ShoppingItem>> toggleBoughtStatus(String listId, String itemId, ItemStatus status);
  Future<Result<ShoppingItem>> updateItem(String listId, String itemId, ShoppingItem item);
}
