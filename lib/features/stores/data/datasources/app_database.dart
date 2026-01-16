import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

part 'app_database.g.dart';

// Table for Stores
class Stores extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  RealColumn get latitude => real()();
  RealColumn get longitude => real()();
  RealColumn get radius => real().withDefault(const Constant(100.0))();
  TextColumn get address => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [Stores])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  // CRUD Operations
  Future<List<Store>> getAllStores() => select(stores).get();
  Stream<List<Store>> watchAllStores() => select(stores).watch();
  Future<void> insertStore(StoresCompanion store) => into(stores).insert(store);
  Future<void> deleteStore(String id) => (delete(stores)..where((t) => t.id.equals(id))).go();
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'db.sqlite'));
    return NativeDatabase(file);
  });
}
