import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/shopping_list.dart';
import '../../domain/repositories/lists_repository.dart';
import '../datasources/lists_remote_datasource.dart';

class ListsRepositoryImpl implements ListsRepository {
  final ListsRemoteDataSource remoteDataSource;

  ListsRepositoryImpl(this.remoteDataSource);

  @override
  Future<Result<List<ShoppingList>>> getLists() async {
    try {
      final result = await remoteDataSource.getLists();
      return Success(result);
    } on ServerException catch (e) {
      return FailureResult(ServerFailure(e.message));
    } catch (e) {
      return const FailureResult(ServerFailure());
    }
  }

  @override
  Future<Result<ShoppingList>> createList(String name) async {
    try {
      final result = await remoteDataSource.createList(name);
      return Success(result);
    } on ServerException catch (e) {
      return FailureResult(ServerFailure(e.message));
    } catch (e) {
      return const FailureResult(ServerFailure());
    }
  }

  @override
  Future<Result<ShoppingList>> joinList(String inviteCode) async {
    try {
      final result = await remoteDataSource.joinList(inviteCode);
      return Success(result);
    } on ServerException catch (e) {
      return FailureResult(ServerFailure(e.message));
    } catch (e) {
      return const FailureResult(ServerFailure());
    }
  }

  @override
  Future<Result<void>> deleteList(String listId) async {
    // Implement delete if needed, for now just success
    return const Success(null);
  }
  @override
  Future<Result<ShoppingList>> getListDetails(String listId) async {
    try {
      final result = await remoteDataSource.getListDetails(listId);
      return Success(result);
    } on ServerException catch (e) {
      return FailureResult(ServerFailure(e.message));
    } catch (e) {
      return const FailureResult(ServerFailure());
    }
  }
}
