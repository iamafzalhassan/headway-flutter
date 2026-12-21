import 'package:dartz/dartz.dart';
import 'package:headway/core/error/failure.dart';
import 'package:headway/domain/entities/article_block.dart';
import 'package:headway/domain/entities/news_category.dart';
import 'package:headway/domain/entities/story.dart';
import 'package:headway/domain/entities/story_cluster.dart';

abstract interface class NewsRepository {
  Future<Either<Failure, List<ArticleBlock>>> article(Story story);

  Future<Either<Failure, List<Story>>> bookmarked();

  Future<Either<Failure, Map<NewsCategory, List<StoryCluster>>>> clusters();

  Future<Either<Failure, int>> fillPageDetails();

  Future<Either<Failure, bool>> isStale();

  Future<Either<Failure, Unit>> markRead(List<String> links);

  Future<Either<Failure, int>> refresh({bool force = false});

  Future<Either<Failure, Unit>> setBookmarked(String link, bool isBookmarked);
}
