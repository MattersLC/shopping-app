import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get_it/get_it.dart';

import '../../features/auth/data/datasources/auth_local_datasource.dart';
import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/get_current_user_usecase.dart';
import '../../features/auth/domain/usecases/login_usecase.dart';
import '../../features/auth/domain/usecases/register_usecase.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/lists/data/datasources/lists_remote_datasource.dart';
import '../../features/lists/data/repositories/lists_repository_impl.dart';
import '../../features/lists/domain/repositories/lists_repository.dart';
import '../../features/lists/domain/usecases/list_usecases.dart';
import '../../features/lists/presentation/bloc/lists_bloc.dart';
import '../../features/lists/presentation/bloc/detail/list_detail_bloc.dart';
import '../../features/lists/domain/ports/list_updates_stream.dart';
import '../../features/lists/data/datasources/mqtt_list_updates_stream.dart';
import '../../features/items/data/datasources/items_remote_datasource.dart';
import '../../features/items/data/repositories/items_repository_impl.dart';
import '../../features/items/domain/repositories/items_repository.dart';
import '../../features/items/domain/usecases/items_usecases.dart';
import '../../features/lists/domain/usecases/get_list_details_usecase.dart';
import '../../features/stores/domain/usecases/get_stores_usecase.dart';
import '../../features/items/presentation/bloc/add_edit_item_bloc.dart';
import '../../features/stores/data/datasources/app_database.dart';
import '../../features/stores/data/repositories/stores_repository_impl.dart';
import '../../features/stores/domain/repositories/stores_repository.dart';
import '../../features/stores/presentation/bloc/stores_bloc.dart';
import '../../features/stores/services/geofencing_service.dart';
import '../network/dio_client.dart';

final GetIt locator = GetIt.instance;

Future<void> setupLocator() async {
  // Core
  locator.registerLazySingleton<FlutterSecureStorage>(() => const FlutterSecureStorage());
  locator.registerLazySingleton<Dio>(() => Dio());
  locator.registerLazySingleton<DioClient>(() => DioClient(locator(), locator()));

  // Features - Auth
  locator.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(locator()),
  );
  locator.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(locator<DioClient>().dio), // Use the dio instance from DioClient
  );
  locator.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: locator(),
      localDataSource: locator(),
    ),
  );

  locator.registerLazySingleton(() => LoginUseCase(locator()));
  locator.registerLazySingleton(() => RegisterUseCase(locator()));
  locator.registerLazySingleton(() => GetCurrentUserUseCase(locator()));

  locator.registerFactory(
    () => AuthBloc(
      loginUseCase: locator(),
      registerUseCase: locator(),
      getCurrentUserUseCase: locator(),
      authRepository: locator(),
    ),
  );
  
  // Features - Lists
  locator.registerLazySingleton<ListsRemoteDataSource>(
    () => ListsRemoteDataSourceImpl(locator<DioClient>().dio),
  );
  locator.registerLazySingleton<ListsRepository>(
    () => ListsRepositoryImpl(locator()),
  );

  locator.registerLazySingleton(() => GetListsUseCase(locator()));
  locator.registerLazySingleton(() => CreateListUseCase(locator()));
  locator.registerLazySingleton(() => JoinListUseCase(locator()));

  locator.registerFactory(
    () => ListsBloc(
      getLists: locator(),
      createList: locator(),
      joinList: locator(),
    ),
  );

  // Realtime
  locator.registerLazySingleton<ListUpdatesStream>(() => MqttListUpdatesStream());

  // Features - Items
  locator.registerLazySingleton<ItemsRemoteDataSource>(
    () => ItemsRemoteDataSourceImpl(locator<DioClient>().dio),
  );
  locator.registerLazySingleton<ItemsRepository>(
    () => ItemsRepositoryImpl(locator()),
  );


  // Stores Feature
  locator.registerLazySingleton(() => AppDatabase());
  locator.registerLazySingleton(() => FlutterLocalNotificationsPlugin());
  locator.registerLazySingleton(() => GeofencingService(locator()));
  locator.registerLazySingleton<StoresRepository>(() => StoresRepositoryImpl(locator()));
  locator.registerFactory(() => StoresBloc(repository: locator(), geofencingService: locator()));

  locator.registerLazySingleton(() => GetItemsUseCase(locator()));
  locator.registerLazySingleton(() => AddItemUseCase(locator()));
  locator.registerLazySingleton(() => ToggleItemUseCase(locator()));
  locator.registerLazySingleton(() => UpdateItemUseCase(locator()));
  locator.registerLazySingleton(() => GetListDetailsUseCase(locator()));
  locator.registerLazySingleton(() => GetStoresUseCase(locator()));

  // List Detail Bloc
  locator.registerFactory(
    () => ListDetailBloc(
      getListDetails: locator(),
      toggleItem: locator(),
      addItem: locator(),
      updatesStream: locator(),
    ),
  );

  locator.registerFactory(
    () => AddEditItemBloc(
      addItem: locator(), 
      updateItem: locator(),
      getListDetails: locator(),
      getStores: locator(),
    )
  );
}
