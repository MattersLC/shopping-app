import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/utils/result.dart';
import '../../../../items/domain/usecases/items_usecases.dart';
import '../../../../items/domain/entities/shopping_item.dart';

import '../../../domain/usecases/get_list_details_usecase.dart';
import '../../../domain/ports/list_updates_stream.dart';
import 'list_detail_event.dart';
import 'list_detail_state.dart';

class ListDetailBloc extends Bloc<ListDetailEvent, ListDetailState> {
  final GetListDetailsUseCase getListDetails;
  final ToggleItemUseCase toggleItem;
  final AddItemUseCase addItem;
  final ListUpdatesStream updatesStream;
  StreamSubscription? _updatesSubscription;

  ListDetailBloc({
    required this.getListDetails,
    required this.toggleItem,
    required this.addItem,
    required this.updatesStream,
  }) : super(const ListDetailState()) {
    on<LoadListItems>(_onLoadListItems);
    on<ToggleItemRequested>(_onToggleItem);
    on<ListUpdateReceived>(_onListUpdateReceived);
    on<QuickAddItemRequested>(_onQuickAddItem);
  }

  // ... close

  Future<void> _onLoadListItems(LoadListItems event, Emitter<ListDetailState> emit) async {
    emit(state.copyWith(status: ListDetailStatus.loading, listId: event.listId));
    
    await _updatesSubscription?.cancel();
    await updatesStream.connect();
    await updatesStream.subscribeToList(event.listId);
    _updatesSubscription = updatesStream.onListUpdated.listen((listId) {
       if (listId == event.listId) {
         add(ListUpdateReceived(listId));
       }
    });

    final result = await getListDetails(event.listId);
    
    if (result is Success) {
      final list = (result as Success).data;
      emit(state.copyWith(
        status: ListDetailStatus.success,
        items: list.items,
        members: list.members,
        inviteCode: list.inviteCode,
      ));
    } else {
      emit(state.copyWith(
        status: ListDetailStatus.failure,
        errorMessage: (result as FailureResult).failure.message,
      ));
    }
  }

  Future<void> _onListUpdateReceived(ListUpdateReceived event, Emitter<ListDetailState> emit) async {
    final result = await getListDetails(event.listId);
    if (result is Success) {
      final list = (result as Success).data;
      emit(state.copyWith(
        items: list.items,
        members: list.members,
        inviteCode: list.inviteCode,
      ));
    }
  }

  Future<void> _onToggleItem(ToggleItemRequested event, Emitter<ListDetailState> emit) async {
    final currentItems = List.of(state.items);
    final index = currentItems.indexWhere((i) => i.id == event.itemId);
    if (index != -1) {
      final oldItem = currentItems[index];
      final newItem = oldItem.copyWith(status: event.status);
      currentItems[index] = newItem;
      emit(state.copyWith(items: currentItems));

      final result = await toggleItem(ToggleItemParams(state.listId, event.itemId, event.status));
      if (result is FailureResult) {
        currentItems[index] = oldItem;
        emit(state.copyWith(items: currentItems, errorMessage: (result as FailureResult).failure.message));
      }
    }
  }

  Future<void> _onQuickAddItem(QuickAddItemRequested event, Emitter<ListDetailState> emit) async {
    // Optimistic update could be nice, but for now just call API and refresh.
    // Or reuse AddItemUseCase. It requires AddItemParams.
    
    final params = AddItemParams(
      listId: state.listId,
      title: event.name,
      quantity: 1, // Default
      status: ItemStatus.pending,
    );
    
    final result = await addItem(params);
    
    if (result is Success) {
       // Item added. Refresh list.
       add(LoadListItems(state.listId));
    } else {
       emit(state.copyWith(errorMessage: (result as FailureResult).failure.message));
    }
  }
}
