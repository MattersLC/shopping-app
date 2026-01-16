import '../../../../core/utils/result.dart';
import '../entities/shopping_list.dart';

abstract class ListsRepository {
  Future<Result<List<ShoppingList>>> getLists();
  Future<Result<ShoppingList>> createList(String name);
  Future<Result<ShoppingList>> joinList(String inviteCode);
  Future<Result<ShoppingList>> getListDetails(String listId);
}
