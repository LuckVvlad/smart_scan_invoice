part of 'home_bloc.dart';

abstract class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object> get props => [];
}

class PickImageEvent extends HomeEvent {
  final ImageSource source;

  const PickImageEvent(this.source);

  @override
  List<Object> get props => [source];
}

class UploadImageEvent extends HomeEvent {
  final List<String> imagePaths;
  final String folderName;

  const UploadImageEvent(this.imagePaths, this.folderName);

  @override
  List<Object> get props => [imagePaths, folderName];
}

class ResetHomeEvent extends HomeEvent {}

class RemoveImageEvent extends HomeEvent {
  final int index;

  const RemoveImageEvent(this.index);

  @override
  List<Object> get props => [index];
}

class ReorderImageEvent extends HomeEvent {
  final int oldIndex;
  final int newIndex;

  const ReorderImageEvent(this.oldIndex, this.newIndex);

  @override
  List<Object> get props => [oldIndex, newIndex];
}

class TestConnectionEvent extends HomeEvent {}
