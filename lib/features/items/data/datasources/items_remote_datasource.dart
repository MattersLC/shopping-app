import 'package:dio/dio.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_contract.dart';
import '../models/item_model.dart';
import '../../../lists/data/models/list_model.dart';
import '../../domain/entities/shopping_item.dart';

abstract class ItemsRemoteDataSource {
  Future<List<ItemModel>> getItems(String listId);
  Future<ItemModel> addItem(
    String listId, 
    String title, 
    int quantity, 
    String? preferredStoreKey, 
    String? preferredStoreLabel, 
    String? preferredBuyerUserId, 
    String? note,
    ItemStatus status
  );
  Future<ItemModel> toggleBoughtStatus(String listId, String itemId, ItemStatus status);
  Future<ItemModel> updateItem(String listId, String itemId, ShoppingItem item);
}

class ItemsRemoteDataSourceImpl implements ItemsRemoteDataSource {
  final Dio dio;
  ItemsRemoteDataSourceImpl(this.dio);

  @override
  Future<List<ItemModel>> getItems(String listId) async {
    try {
      final response = await dio.get(ApiConstants.listItems(listId));
      return (response.data as List).map((e) => ItemModel.fromJson(e).copyWith(listId: listId)).toList();
    } on DioException catch (e) {
      throw ServerException(message: e.message ?? "Failed to fetch items");
    }
  }

  @override
  Future<ItemModel> addItem(
    String listId, 
    String title, 
    int quantity, 
    String? preferredStoreKey, 
    String? preferredStoreLabel, 
    String? preferredBuyerUserId, 
    String? note,
    ItemStatus status
  ) async {
    try {
      final response = await dio.post(ApiConstants.listItems(listId), data: {
        'title': title,
        'quantity': quantity,
        'preferredStoreKey': preferredStoreKey,
        'preferredStoreLabel': preferredStoreLabel,
        'preferredBuyerUserId': preferredBuyerUserId,
        'notes': note,
      });
      // API returns the updated ListModel, so we parse it and extract the last item
      final listData = ShoppingListModel.fromJson(response.data);
      // Assuming the new item is appended at the end
      if (listData.items.isNotEmpty) {
        return listData.items.last as ItemModel;
      } else {
        throw ServerException(message: "Item created but not found in response");
      }
    } on DioException catch (e) {
      throw ServerException(message: e.message ?? "Failed to add item");
    }
  }

  @override
  Future<ItemModel> toggleBoughtStatus(String listId, String itemId, ItemStatus status) async {
    try {
      final endpoint = status == ItemStatus.bought ? ApiConstants.markBought(listId, itemId) : ApiConstants.markUnbought(listId, itemId);
      final response = await dio.patch(endpoint);
      
      final listData = ShoppingListModel.fromJson(response.data);
      // Find the item in the returned list
      final updatedItem = listData.items.firstWhere(
        (item) => item.id == itemId,
        orElse: () => throw ServerException(message: "Item toggled but not found in response"),
      );
      
      return updatedItem as ItemModel;
    } on DioException catch (e) {
      throw ServerException(message: e.message ?? "Failed to toggle status");
    }
  }

  @override
  Future<ItemModel> updateItem(String listId, String itemId, ShoppingItem item) async {
    try {

      print("-------------------------------------");
      print("ok, it's supposed that we should see this");
      print("Here's the data: listId -> $listId -> itemId -> $itemId");

      final response = await dio.put(ApiConstants.updateItem(listId, itemId), data: {
        'title': item.title,
        'quantity': item.quantity,
        'preferredStoreKey': item.preferredStoreKey,
        'preferredStoreLabel': item.preferredStoreLabel,
        'preferredBuyerUserId': item.preferredBuyerUserId,
        'notes': item.notes,
      });
      return ItemModel.fromJson(response.data);
    } on DioException catch (e) {
      throw ServerException(message: e.message ?? "Failed to update item");
    }
  }
}
