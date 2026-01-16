import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/result.dart';
import '../entities/shopping_list.dart';
import '../repositories/lists_repository.dart';

class GetListsUseCase implements UseCase<List<ShoppingList>, NoParams> {
  final ListsRepository repository;
  GetListsUseCase(this.repository);
  @override
  Future<Result<List<ShoppingList>>> call(NoParams params) => repository.getLists();
}

class CreateListUseCase implements UseCase<ShoppingList, String> {
  final ListsRepository repository;
  CreateListUseCase(this.repository);
  @override
  Future<Result<ShoppingList>> call(String listName) => repository.createList(listName);
}

class JoinListUseCase implements UseCase<ShoppingList, String> {
  final ListsRepository repository;
  JoinListUseCase(this.repository);
  @override
  Future<Result<ShoppingList>> call(String inviteCode) => repository.joinList(inviteCode);
}
