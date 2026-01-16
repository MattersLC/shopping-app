import '../../../../core/utils/result.dart';
import '../entities/store.dart';

abstract class StoresRepository {
  Future<Result<List<Store>>> getStores();
  Stream<List<Store>> watchStores();
  Future<Result<void>> addStore(Store store);
  Future<Result<void>> deleteStore(String id);
}
