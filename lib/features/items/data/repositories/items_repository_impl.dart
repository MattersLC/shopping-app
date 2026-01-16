import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/shopping_item.dart';
import '../../domain/repositories/items_repository.dart';
import '../datasources/items_remote_datasource.dart';

class ItemsRepositoryImpl implements ItemsRepository {
  final ItemsRemoteDataSource remoteDataSource;
  ItemsRepositoryImpl(this.remoteDataSource);

  @override
  Future<Result<List<ShoppingItem>>> getItems(String listId) async {
    try {
      final result = await remoteDataSource.getItems(listId);
      return Success(result);
    } on ServerException catch (e) {
      return FailureResult(ServerFailure(e.message));
    } catch (e) {
      return const FailureResult(ServerFailure());
    }
  }

  @override
  Future<Result<ShoppingItem>> addItem(
    String listId, 
    String title, 
    int quantity, 
    ItemStatus status,
    String? preferredStoreKey, 
    String? preferredStoreLabel,
    String? preferredBuyerUserId,
    String? note
  ) async {
    try {
      final result = await remoteDataSource.addItem(
        listId, 
        title, 
        quantity, 
        preferredStoreKey, 
        preferredStoreLabel,
        preferredBuyerUserId,
        note,
        status
      );
      return Success(result);
    } on ServerException catch (e) {
       return FailureResult(ServerFailure(e.message));
    } catch (e) {
      return const FailureResult(ServerFailure());
    }
  }

  @override
  Future<Result<ShoppingItem>> toggleBoughtStatus(String listId, String itemId, ItemStatus status) async {
     try {
       final result = await remoteDataSource.toggleBoughtStatus(listId, itemId, status);
       return Success(result);
     } on ServerException catch (e) {
       return FailureResult(ServerFailure(e.message));
     } catch (e) {
       return const FailureResult(ServerFailure());
     }
  }

  @override
  Future<Result<ShoppingItem>> updateItem(String listId, String itemId, ShoppingItem item) async {
    try {
      final result = await remoteDataSource.updateItem(listId, itemId, item);
      return Success(result);
    } on ServerException catch (e) {
      return FailureResult(ServerFailure(e.message));
    } catch (e) {
      return const FailureResult(ServerFailure());
    }
  }
}
