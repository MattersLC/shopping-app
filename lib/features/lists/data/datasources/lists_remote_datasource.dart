import 'package:dio/dio.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_contract.dart';
import '../models/list_model.dart';

abstract class ListsRemoteDataSource {
  Future<List<ShoppingListModel>> getLists();
  Future<ShoppingListModel> createList(String name);
  Future<ShoppingListModel> joinList(String inviteCode);
  Future<ShoppingListModel> getListDetails(String listId);

}

class ListsRemoteDataSourceImpl implements ListsRemoteDataSource {
  final Dio dio;
  ListsRemoteDataSourceImpl(this.dio);

  @override
  Future<List<ShoppingListModel>> getLists() async {
    try {
      final response = await dio.get(ApiConstants.lists);
      final list = (response.data as List).map((e) => ShoppingListModel.fromJson(e)).toList();
      return list;
    } on DioException catch (e) {
      throw ServerException(message: e.message ?? "Failed to fetch lists");
    }
  }

  @override
  Future<ShoppingListModel> createList(String name) async {
    try {
      final response = await dio.post(ApiConstants.lists, data: {'name': name});
      return ShoppingListModel.fromJson(response.data);
    } on DioException catch (e) {
      throw ServerException(message: e.message ?? "Failed to create list");
    }
  }

  @override
  Future<ShoppingListModel> joinList(String inviteCode) async {
    try {
      // NOTE: ApiContract says joinList(id) => /lists/join, but here we pass invite code.
      // Assuming generic /lists/join endpoint accepting code.
      final response = await dio.post(ApiConstants.joinList, data: {'invitationCode': inviteCode}); 
      return ShoppingListModel.fromJson(response.data);
    } on DioException catch (e) {
      throw ServerException(message: e.message ?? "Failed to join list");
    }
  }

  @override
  Future<ShoppingListModel> getListDetails(String listId) async {
    try {
      final response = await dio.get(ApiConstants.listDetail(listId));
      return ShoppingListModel.fromJson(response.data);
    } on DioException catch (e) {
      throw ServerException(message: e.message ?? "Failed to get list details");
    }
  }
}
