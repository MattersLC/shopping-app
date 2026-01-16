part of 'add_edit_item_bloc.dart';

enum AddEditItemStatus { initial, loading, success, failure }

class AddEditItemState extends Equatable {
  final AddEditItemStatus status;
  final String? errorMessage;
  final bool isLoadingData;
  final List<ListMember> members;
  final List<Store> stores;

  const AddEditItemState({
    this.status = AddEditItemStatus.initial,
    this.errorMessage,
    this.isLoadingData = false,
    this.members = const [],
    this.stores = const [],
  });

  AddEditItemState copyWith({
    AddEditItemStatus? status,
    String? errorMessage,
    bool? isLoadingData,
    List<ListMember>? members,
    List<Store>? stores,
  }) {
    return AddEditItemState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      isLoadingData: isLoadingData ?? this.isLoadingData,
      members: members ?? this.members,
      stores: stores ?? this.stores,
    );
  }

  @override
  List<Object?> get props => [status, errorMessage, isLoadingData, members, stores];
}
