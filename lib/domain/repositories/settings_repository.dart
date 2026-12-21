import 'package:dartz/dartz.dart';
import 'package:headway/core/error/failure.dart';
import 'package:headway/domain/entities/feed_source.dart';

abstract interface class SettingsRepository {
  Future<Either<Failure, Unit>> addMuteWord(String word);

  Future<Either<Failure, Unit>> addSource(FeedSource source);

  Future<Either<Failure, List<String>>> muteWords();

  Future<Either<Failure, Unit>> removeMuteWord(String word);

  Future<Either<Failure, Unit>> removeSource(int id);

  Future<Either<Failure, int>> retentionDays();

  Future<Either<Failure, Unit>> setRetentionDays(int days);

  Future<Either<Failure, Unit>> setSourceEnabled(int id, bool enabled);

  Future<Either<Failure, List<FeedSource>>> sources();
}
