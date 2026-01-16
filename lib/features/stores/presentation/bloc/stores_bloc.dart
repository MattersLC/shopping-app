import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/store.dart';
import '../../domain/repositories/stores_repository.dart';
import '../../services/geofencing_service.dart';

// Event
abstract class StoresEvent extends Equatable {
  const StoresEvent();
  @override
  List<Object?> get props => [];
}

class LoadStores extends StoresEvent {}

class AddStoreRequested extends StoresEvent {
  final String name;
  final String address;
  final double latitude;
  final double longitude;

  const AddStoreRequested({required this.name, required this.address, required this.latitude, required this.longitude});

  @override
  List<Object?> get props => [name, address, latitude, longitude];
}

class DeleteStoreRequested extends StoresEvent {
  final String id;
  const DeleteStoreRequested(this.id);
  
  @override
  List<Object?> get props => [id];
}

class CheckProximityRequested extends StoresEvent {}

// State
enum StoresStatus { initial, loading, success, failure }

class StoresState extends Equatable {
  final StoresStatus status;
  final List<Store> stores;
  final String? errorMessage;

  const StoresState({
    this.status = StoresStatus.initial,
    this.stores = const [],
    this.errorMessage,
  });

  StoresState copyWith({
    StoresStatus? status,
    List<Store>? stores,
    String? errorMessage,
  }) {
    return StoresState(
      status: status ?? this.status,
      stores: stores ?? this.stores,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, stores, errorMessage];
}

// Bloc
class StoresBloc extends Bloc<StoresEvent, StoresState> {
  final StoresRepository repository;
  final GeofencingService geofencingService;

  StoresBloc({required this.repository, required this.geofencingService}) : super(const StoresState()) {
    on<LoadStores>(_onLoadStores);
    on<AddStoreRequested>(_onAddStore);
    on<DeleteStoreRequested>(_onDeleteStore);
    on<CheckProximityRequested>(_onCheckProximity);
  }

  Future<void> _onLoadStores(LoadStores event, Emitter<StoresState> emit) async {
    emit(state.copyWith(status: StoresStatus.loading));
    await emit.forEach(
      repository.watchStores(),
      onData: (List<Store> stores) {
         add(CheckProximityRequested()); // Check valid location when stores load/update
         return state.copyWith(status: StoresStatus.success, stores: stores);
      },
      onError: (e, s) => state.copyWith(status: StoresStatus.failure, errorMessage: "Failed to load stores"),
    );
  }

  Future<void> _onAddStore(AddStoreRequested event, Emitter<StoresState> emit) async {
    final store = Store(
      id: DateTime.now().toIso8601String(), // Simple ID gen
      name: event.name,
      address: event.address,
      latitude: event.latitude,
      longitude: event.longitude,
    );
    final result = await repository.addStore(store);
    if (result is FailureResult) {
       emit(state.copyWith(errorMessage: result.failure.message));
    }
  }

  Future<void> _onDeleteStore(DeleteStoreRequested event, Emitter<StoresState> emit) async {
    final result = await repository.deleteStore(event.id);
     if (result is FailureResult) {
       emit(state.copyWith(errorMessage: result.failure.message));
    }
  }

  Future<void> _onCheckProximity(CheckProximityRequested event, Emitter<StoresState> emit) async {
    try {
      final position = await geofencingService.getCurrentPosition();
      await geofencingService.checkProximity(position, state.stores);
    } catch (e) {
      // Ignore proximity errors (e.g. permission denied)
    }
  }
}
