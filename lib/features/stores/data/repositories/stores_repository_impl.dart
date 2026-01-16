import 'package:drift/drift.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../data/datasources/app_database.dart' as db;
import '../../domain/entities/store.dart' as domain;
import '../../domain/repositories/stores_repository.dart';

class StoresRepositoryImpl implements StoresRepository {
  final db.AppDatabase database;

  StoresRepositoryImpl(this.database);

  @override
  Future<Result<List<domain.Store>>> getStores() async {
    try {
      final daos = await database.getAllStores();
      return Success(daos.map((dao) => domain.Store(
        id: dao.id,
        name: dao.name,
        latitude: dao.latitude,
        longitude: dao.longitude,
        radius: dao.radius,
        address: dao.address,
      )).toList());
    } catch (e) {
      return const FailureResult(CacheFailure());
    }
  }

  @override
  Stream<List<domain.Store>> watchStores() {
    return database.watchAllStores().map((daos) => daos.map((dao) => domain.Store(
          id: dao.id,
          name: dao.name,
          latitude: dao.latitude,
          longitude: dao.longitude,
          radius: dao.radius,
          address: dao.address,
        )).toList());
  }

  @override
  Future<Result<void>> addStore(domain.Store store) async {
    try {
      await database.insertStore(db.StoresCompanion(
        id: Value(store.id),
        name: Value(store.name),
        latitude: Value(store.latitude),
        longitude: Value(store.longitude),
        radius: Value(store.radius),
        address: Value(store.address),
      ));
      return const Success(null);
    } catch (e) {
      return const FailureResult(CacheFailure());
    }
  }

  @override
  Future<Result<void>> deleteStore(String id) async {
     try {
       await database.deleteStore(id);
       return const Success(null);
     } catch (e) {
       return const FailureResult(CacheFailure());
     }
  }
}
