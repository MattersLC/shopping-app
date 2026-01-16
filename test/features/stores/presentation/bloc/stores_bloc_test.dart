import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shopping_list_app/core/utils/result.dart';
import 'package:shopping_list_app/features/stores/domain/entities/store.dart';
import 'package:shopping_list_app/features/stores/domain/repositories/stores_repository.dart';
import 'package:shopping_list_app/features/stores/presentation/bloc/stores_bloc.dart';
import 'package:shopping_list_app/features/stores/services/geofencing_service.dart';

class MockStoresRepository extends Mock implements StoresRepository {}
class MockGeofencingService extends Mock implements GeofencingService {}
class FakePosition extends Fake implements Position {}

void main() {
  late StoresBloc bloc;
  late MockStoresRepository repository;
  late MockGeofencingService geofencingService;

  setUpAll(() {
    registerFallbackValue(FakePosition());
  });

  setUp(() {
    repository = MockStoresRepository();
    geofencingService = MockGeofencingService();
    bloc = StoresBloc(repository: repository, geofencingService: geofencingService);
    registerFallbackValue(const Store(id: '1', name: 'name', latitude: 0, longitude: 0, address: 'address'));
  });

  tearDown(() {
    bloc.close();
  });

  const tStore = Store(
    id: '1',
    name: 'Test Store',
    latitude: 37.0,
    longitude: -122.0,
    address: '123 Test St',
  );

  test('initial state is correct', () {
    expect(bloc.state, const StoresState(status: StoresStatus.initial, stores: [], errorMessage: null));
  });

  group('LoadStores', () {
    blocTest<StoresBloc, StoresState>(
      'emits [loading, success] when subscription returns stores',
      build: () {
        when(() => repository.watchStores()).thenAnswer((_) => Stream.value([tStore]));
        when(() => geofencingService.getCurrentPosition()).thenAnswer((_) async => 
             Position(longitude: 0, latitude: 0, timestamp: DateTime.now(), accuracy: 0, altitude: 0, heading: 0, speed: 0, speedAccuracy: 0, altitudeAccuracy: 0, headingAccuracy: 0));
        when(() => geofencingService.checkProximity(any(), any())).thenAnswer((_) async {});
        return bloc;
      },
      act: (bloc) => bloc.add(LoadStores()),
      expect: () => [
        const StoresState(status: StoresStatus.loading),
        StoresState(status: StoresStatus.success, stores: [tStore]),
      ],
    );
  });

  group('AddStoreRequested', () {
    blocTest<StoresBloc, StoresState>(
      'calls repository.addStore',
      build: () {
        when(() => repository.addStore(any())).thenAnswer((_) async => const Success(null));
        return bloc;
      },
      act: (bloc) => bloc.add(const AddStoreRequested(name: 'New Store', address: 'Addr', latitude: 10, longitude: 10)),
      verify: (_) {
        verify(() => repository.addStore(any())).called(1);
      },
    );
  });
}
