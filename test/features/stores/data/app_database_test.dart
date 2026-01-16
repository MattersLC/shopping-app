import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_list_app/features/stores/data/datasources/app_database.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  test('can insert and retrieve stores', () async {
    const store = StoresCompanion(
      id: Value('1'),
      name: Value('Test Store'),
      latitude: Value(37.0),
      longitude: Value(-122.0),
      address: Value('123 Test St'),
      radius: Value(100.0),
    );

    await database.insertStore(store);

    final allStores = await database.getAllStores();
    expect(allStores.length, 1);
    expect(allStores.first.name, 'Test Store');
  });

  test('can delete store', () async {
    const store = StoresCompanion(
      id: Value('1'),
      name: Value('Test Store'),
      latitude: Value(37.0),
      longitude: Value(-122.0),
      address: Value('123 Test St'),
    );

    await database.insertStore(store);
    await database.deleteStore('1');

    final allStores = await database.getAllStores();
    expect(allStores, isEmpty);
  });
}
