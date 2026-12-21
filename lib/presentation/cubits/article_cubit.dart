import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:headway/domain/entities/story.dart';
import 'package:headway/domain/repositories/news_repository.dart';
import 'package:headway/presentation/cubits/article_state.dart';

class ArticleCubit extends Cubit<ArticleState> {
  final NewsRepository _repository;

  ArticleCubit(this._repository) : super(const ArticleState());

  Future<void> load(Story story) async {
    emit(const ArticleState());
    final result = await _repository.article(story);
    if (isClosed) return;
    result.fold((_) => emit(const ArticleState(status: ArticleStatus.failed)), (blocks) => emit(ArticleState(blocks: blocks, status: blocks.isEmpty ? ArticleStatus.unavailable : ArticleStatus.loaded)));
  }
}
