import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/result.dart';
import '../entities/store.dart';
import '../repositories/stores_repository.dart';

class GetStoresUseCase implements UseCase<List<Store>, NoParams> {
  final StoresRepository repository;

  GetStoresUseCase(this.repository);

  @override
  Future<Result<List<Store>>> call(NoParams params) async {
    return await repository.getStores();
  }
}
