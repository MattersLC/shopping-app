import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/result.dart';
import '../../../lists/domain/entities/list_member.dart';
import '../../../lists/domain/usecases/get_list_details_usecase.dart';
import '../../../stores/domain/entities/store.dart';
import '../../../stores/domain/usecases/get_stores_usecase.dart';
import '../../domain/entities/shopping_item.dart';
import '../../domain/usecases/items_usecases.dart';

part 'add_edit_item_event.dart';
part 'add_edit_item_state.dart';

class AddEditItemBloc extends Bloc<AddEditItemEvent, AddEditItemState> {
  final AddItemUseCase addItem;
  final UpdateItemUseCase updateItem;
  final GetListDetailsUseCase getListDetails;
  final GetStoresUseCase getStores;

  AddEditItemBloc({
    required this.addItem,
    required this.updateItem,
    required this.getListDetails,
    required this.getStores,
  }) : super(const AddEditItemState()) {
    on<AddItemSubmitted>(_onAddSubmitted);
    on<EditItemSubmitted>(_onEditSubmitted);
    on<LoadAddEditData>(_onLoadData);
  }

  Future<void> _onLoadData(LoadAddEditData event, Emitter<AddEditItemState> emit) async {
    emit(state.copyWith(isLoadingData: true));

    // Fetch concurrently
    final results = await Future.wait([
      getListDetails(event.listId),
      getStores(NoParams()),
    ]);
    
    final detailsRes = results[0] as Result<dynamic>;
    final storesRes = results[1] as Result<List<Store>>;

    List<ListMember> members = [];
    List<Store> stores = [];
    
    if (detailsRes is Success) {
       final list = (detailsRes as Success).data;
       // Assuming list is ShoppingList, dynamic usage or cast
       try {
         members = (list as dynamic).members;
       } catch (e) {
         // handle mismatch
       }
    }
    
    storesRes.fold(
      (failure) => null,
      (list) => stores = list,
    );

    emit(state.copyWith(
      isLoadingData: false,
      members: members,
      stores: stores,
    ));


  }

  Future<void> _onAddSubmitted(AddItemSubmitted event, Emitter<AddEditItemState> emit) async {
    emit(state.copyWith(status: AddEditItemStatus.loading));

    final params = AddItemParams(
      listId: event.listId,
      title: event.title,
      quantity: event.quantity,
      preferredStoreKey: event.preferredStoreKey,
      preferredStoreLabel: event.preferredStoreLabel,
      preferredBuyerUserId: event.preferredBuyerUserId,
      note: event.note,
    );
    final result = await addItem(params);

    result.fold(
      (failure) => emit(state.copyWith(status: AddEditItemStatus.failure, errorMessage: failure.message)),
      (item) => emit(state.copyWith(status: AddEditItemStatus.success)),
    );
  }

  Future<void> _onEditSubmitted(EditItemSubmitted event, Emitter<AddEditItemState> emit) async {
    emit(state.copyWith(status: AddEditItemStatus.loading));

    final result = await updateItem(UpdateItemParams(event.item.listId, event.item.id, event.item));

    result.fold(
      (failure) => emit(state.copyWith(status: AddEditItemStatus.failure, errorMessage: failure.message)),
      (item) => emit(state.copyWith(status: AddEditItemStatus.success)),
    );
  }
}
