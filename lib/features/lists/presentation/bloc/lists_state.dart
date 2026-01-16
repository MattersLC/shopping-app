import 'package:equatable/equatable.dart';
import '../../domain/entities/shopping_list.dart';

enum ListsStatus { initial, loading, success, failure }

class ListsState extends Equatable {
  final ListsStatus status;
  final ListsStatus actionStatus; // For create/join actions
  final List<ShoppingList> lists;
  final String? errorMessage;
  
  // Form State
  final String joinCode;
  final String createName;

  bool get isJoinFormValid => joinCode.length == 6;
  bool get isCreateFormValid => createName.trim().isNotEmpty;

  const ListsState({
    this.status = ListsStatus.initial,
    this.actionStatus = ListsStatus.initial,
    this.lists = const [],
    this.errorMessage,
    this.joinCode = '',
    this.createName = '',
  });

  ListsState copyWith({
    ListsStatus? status,
    ListsStatus? actionStatus,
    List<ShoppingList>? lists,
    String? errorMessage,
    String? joinCode,
    String? createName,
  }) {
    return ListsState(
      status: status ?? this.status,
      actionStatus: actionStatus ?? this.actionStatus,
      lists: lists ?? this.lists,
      errorMessage: errorMessage,
      joinCode: joinCode ?? this.joinCode,
      createName: createName ?? this.createName,
    );
  }

  @override
  List<Object?> get props => [status, actionStatus, lists, errorMessage, joinCode, createName];
}
