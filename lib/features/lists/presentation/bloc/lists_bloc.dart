import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/result.dart';
import '../../domain/usecases/list_usecases.dart';
import 'lists_event.dart';
import 'lists_state.dart';

class ListsBloc extends Bloc<ListsEvent, ListsState> {
  final GetListsUseCase getLists;
  final CreateListUseCase createList;
  final JoinListUseCase joinList;

  ListsBloc({
    required this.getLists,
    required this.createList,
    required this.joinList,
  }) : super(const ListsState()) {
    on<LoadLists>(_onLoadLists);
    on<JoinCodeChanged>(_onJoinCodeChanged);
    on<CreateNameChanged>(_onCreateNameChanged);
    on<CreateListRequested>(_onCreateList);
    on<JoinListRequested>(_onJoinList);
  }

  Future<void> _onLoadLists(LoadLists event, Emitter<ListsState> emit) async {
    // Reset action status when loading lists so prior actions don't affect UI
    emit(state.copyWith(status: ListsStatus.loading, actionStatus: ListsStatus.initial));
    final result = await getLists(NoParams());
    if (result is Success) {
      emit(state.copyWith(
        status: ListsStatus.success,
        lists: (result as Success).data,
      ));
    } else {
      emit(state.copyWith(
        status: ListsStatus.failure,
        errorMessage: (result as FailureResult).failure.message,
      ));
    }
  }

  void _onJoinCodeChanged(JoinCodeChanged event, Emitter<ListsState> emit) {
    emit(state.copyWith(joinCode: event.code, actionStatus: ListsStatus.initial));
  }

  void _onCreateNameChanged(CreateNameChanged event, Emitter<ListsState> emit) {
    emit(state.copyWith(createName: event.name, actionStatus: ListsStatus.initial));
  }

  Future<void> _onCreateList(CreateListRequested event, Emitter<ListsState> emit) async {
    if (!state.isCreateFormValid) return;

    emit(state.copyWith(actionStatus: ListsStatus.loading));
    final result = await createList(state.createName); // Use state value
    if (result is Success) {
      final newList = (result as Success).data;
      final updatedLists = List.of(state.lists)..add(newList);
      emit(state.copyWith(
        lists: updatedLists, 
        actionStatus: ListsStatus.success,
        createName: '', // Reset form
      ));
    } else {
      emit(state.copyWith(
        actionStatus: ListsStatus.failure,
        errorMessage: (result as FailureResult).failure.message
      ));
    }
  }

  Future<void> _onJoinList(JoinListRequested event, Emitter<ListsState> emit) async {
    if (!state.isJoinFormValid) return;

    emit(state.copyWith(actionStatus: ListsStatus.loading));
    final result = await joinList(state.joinCode); // Use state value
    if (result is Success) {
       final newList = (result as Success).data;
       final updatedLists = List.of(state.lists)..add(newList);
       emit(state.copyWith(
         lists: updatedLists, 
         actionStatus: ListsStatus.success,
         joinCode: '', // Reset form
       ));
    } else {
      emit(state.copyWith(
        actionStatus: ListsStatus.failure, 
        errorMessage: (result as FailureResult).failure.message
      ));
    }
  }
}
