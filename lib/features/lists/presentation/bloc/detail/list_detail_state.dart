import 'package:equatable/equatable.dart';
import '../../../../items/domain/entities/shopping_item.dart';
import '../../../domain/entities/list_member.dart';

enum ListDetailStatus { initial, loading, success, failure }

class ListDetailState extends Equatable {
  final ListDetailStatus status;
  final String listId;
  final String inviteCode;
  final List<ShoppingItem> items;
  final List<ListMember> members;
  final String? errorMessage;

  const ListDetailState({
    this.status = ListDetailStatus.initial,
    this.listId = '',
    this.inviteCode = '',
    this.items = const [],
    this.members = const [],
    this.errorMessage,
  });

  ListDetailState copyWith({
    ListDetailStatus? status,
    String? listId,
    String? inviteCode,
    List<ShoppingItem>? items,
    List<ListMember>? members,
    String? errorMessage,
  }) {
    return ListDetailState(
      status: status ?? this.status,
      listId: listId ?? this.listId,
      inviteCode: inviteCode ?? this.inviteCode,
      items: items ?? this.items,
      members: members ?? this.members,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, listId, inviteCode, items, members, errorMessage];
}
