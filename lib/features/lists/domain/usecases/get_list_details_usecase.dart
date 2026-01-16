import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/result.dart';
import '../entities/shopping_list.dart';
import '../repositories/lists_repository.dart';

class GetListDetailsUseCase implements UseCase<ShoppingList, String> {
  final ListsRepository repository;

  GetListDetailsUseCase(this.repository);

  @override
  Future<Result<ShoppingList>> call(String listId) async {
    return await repository.getListDetails(listId);
  }
}
