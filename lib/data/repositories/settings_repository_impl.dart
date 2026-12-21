import 'package:dartz/dartz.dart';
import 'package:headway/core/error/cache_exception.dart';
import 'package:headway/core/error/failure.dart';
import 'package:headway/data/datasources/settings_local_data_source.dart';
import 'package:headway/domain/entities/feed_source.dart';
import 'package:headway/domain/repositories/settings_repository.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  final SettingsLocalDataSource _settings;

  SettingsRepositoryImpl(this._settings);

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Right(await action());
    } on CacheException catch (error) {
      return Left(Failure(error.message));
    }
  }

  @override
  Future<Either<Failure, Unit>> addMuteWord(String word) => _guard(() async {
    await _settings.addMuteWord(word);
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> addSource(FeedSource source) => _guard(() async {
    await _settings.addSource(source);
    return unit;
  });

  @override
  Future<Either<Failure, List<String>>> muteWords() => _guard(_settings.muteWords);

  @override
  Future<Either<Failure, Unit>> removeMuteWord(String word) => _guard(() async {
    await _settings.removeMuteWord(word);
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> removeSource(int id) => _guard(() async {
    await _settings.removeSource(id);
    return unit;
  });

  @override
  Future<Either<Failure, int>> retentionDays() => _guard(_settings.retentionDays);

  @override
  Future<Either<Failure, Unit>> setRetentionDays(int days) => _guard(() async {
    await _settings.setRetentionDays(days);
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> setSourceEnabled(int id, bool enabled) => _guard(() async {
    await _settings.setSourceEnabled(id, enabled);
    return unit;
  });

  @override
  Future<Either<Failure, List<FeedSource>>> sources() => _guard(_settings.sources);
}
