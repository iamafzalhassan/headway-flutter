import 'package:get_it/get_it.dart';
import 'package:headway/data/datasources/app_database.dart';
import 'package:headway/data/datasources/feed_remote_data_source.dart';
import 'package:headway/data/datasources/news_local_data_source.dart';
import 'package:headway/data/datasources/settings_local_data_source.dart';
import 'package:headway/data/repositories/news_repository_impl.dart';
import 'package:headway/data/repositories/settings_repository_impl.dart';
import 'package:headway/domain/repositories/news_repository.dart';
import 'package:headway/domain/repositories/settings_repository.dart';
import 'package:headway/presentation/cubits/article_cubit.dart';
import 'package:headway/presentation/cubits/bookmarks_cubit.dart';
import 'package:headway/presentation/cubits/news_cubit.dart';
import 'package:headway/presentation/cubits/settings_cubit.dart';
import 'package:http/http.dart' as http;
import 'package:sqflite/sqflite.dart';

final serviceLocator = GetIt.instance;

Future<void> initDependencies() async {
  final database = await AppDatabase.open();
  serviceLocator
    ..registerSingleton<Database>(database)
    ..registerLazySingleton<http.Client>(http.Client.new)
    ..registerLazySingleton<FeedRemoteDataSource>(() => FeedRemoteDataSourceImpl(serviceLocator()))
    ..registerLazySingleton<NewsLocalDataSource>(() => NewsLocalDataSourceImpl(serviceLocator()))
    ..registerLazySingleton<SettingsLocalDataSource>(() => SettingsLocalDataSourceImpl(serviceLocator()))
    ..registerLazySingleton<NewsRepository>(() => NewsRepositoryImpl(serviceLocator(), serviceLocator(), serviceLocator()))
    ..registerLazySingleton<SettingsRepository>(() => SettingsRepositoryImpl(serviceLocator()))
    ..registerFactory(() => NewsCubit(serviceLocator()))
    ..registerFactory(() => ArticleCubit(serviceLocator()))
    ..registerFactory(() => BookmarksCubit(serviceLocator()))
    ..registerFactory(() => SettingsCubit(serviceLocator()));
}
