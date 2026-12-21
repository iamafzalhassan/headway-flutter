import 'package:equatable/equatable.dart';
import 'package:headway/domain/entities/story.dart';

class BookmarksState extends Equatable {
  final bool isLoading;

  final String? errorMessage;

  final List<Story> stories;

  const BookmarksState({this.isLoading = true, this.errorMessage, this.stories = const []});

  BookmarksState copyWith({bool? isLoading, String? errorMessage, List<Story>? stories}) => BookmarksState(isLoading: isLoading ?? this.isLoading, errorMessage: errorMessage, stories: stories ?? this.stories);

  @override
  List<Object?> get props => [isLoading, errorMessage, stories];
}
