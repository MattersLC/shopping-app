import 'package:equatable/equatable.dart';

abstract class ListsEvent extends Equatable {
  const ListsEvent();
  @override
  List<Object> get props => [];
}

class LoadLists extends ListsEvent {}

class JoinCodeChanged extends ListsEvent {
  final String code;
  const JoinCodeChanged(this.code);
  @override
  List<Object> get props => [code];
}

class CreateNameChanged extends ListsEvent {
  final String name;
  const CreateNameChanged(this.name);
  @override
  List<Object> get props => [name];
}

class CreateListRequested extends ListsEvent {}

class JoinListRequested extends ListsEvent {}
