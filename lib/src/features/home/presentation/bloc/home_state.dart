part of 'home_bloc.dart';

abstract class HomeState extends Equatable {
  const HomeState();

  @override
  List<Object> get props => [];
}

class HomeInitial extends HomeState {}

class HomeLoading extends HomeState {}

class HomeImagePicked extends HomeState {
  final List<String> imagePaths;

  const HomeImagePicked(this.imagePaths);

  @override
  List<Object> get props => [imagePaths];
}

class HomeUploading extends HomeState {
  final List<String> imagePaths;

  const HomeUploading(this.imagePaths);

  @override
  List<Object> get props => [imagePaths];
}

class HomeUploadSuccess extends HomeState {
  final List<String> downloadUrls;

  const HomeUploadSuccess(this.downloadUrls);

  @override
  List<Object> get props => [downloadUrls];
}

class HomeError extends HomeState {
  final String message;

  const HomeError(this.message);

  @override
  List<Object> get props => [message];
}
