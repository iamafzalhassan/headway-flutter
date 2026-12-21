import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:headway/domain/repositories/news_repository.dart';
import 'package:headway/presentation/cubits/bookmarks_state.dart';

class BookmarksCubit extends Cubit<BookmarksState> {
  final NewsRepository _repository;

  BookmarksCubit(this._repository) : super(const BookmarksState());

  Future<void> load() async {
    final result = await _repository.bookmarked();
    if (isClosed) return;
    result.fold((failure) => emit(state.copyWith(errorMessage: failure.message, isLoading: false)), (stories) => emit(state.copyWith(isLoading: false, stories: stories)));
  }
}
