import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:headway/core/error/failure.dart';
import 'package:headway/domain/entities/feed_source.dart';
import 'package:headway/domain/entities/news_category.dart';
import 'package:headway/domain/repositories/settings_repository.dart';
import 'package:headway/presentation/cubits/settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  final SettingsRepository _repository;

  SettingsCubit(this._repository) : super(const SettingsState());

  Future<void> addMuteWord(String word) async {
    final normalized = word.trim().toLowerCase();
    if (normalized.isEmpty || state.muteWords.contains(normalized)) return;
    await _apply(_repository.addMuteWord(normalized));
  }

  Future<bool> addSource(String name, String url, NewsCategory category) async {
    final uri = Uri.tryParse(url.trim());
    if (name.trim().isEmpty || uri == null || !(uri.isScheme('http') || uri.isScheme('https')) || uri.host.isEmpty) {
      emit(state.copyWith(errorMessage: 'Enter a name and a full feed link starting with https://'));
      return false;
    }
    if (state.sources.any((source) => source.name.toLowerCase() == name.trim().toLowerCase())) {
      emit(state.copyWith(errorMessage: 'A source with that name already exists.'));
      return false;
    }
    return _apply(_repository.addSource(FeedSource(category: category, enabled: true, isDefault: false, name: name.trim(), url: uri.toString())), sourcesChanged: true);
  }

  Future<void> removeMuteWord(String word) => _apply(_repository.removeMuteWord(word));

  Future<void> removeSource(int id) => _apply(_repository.removeSource(id));

  Future<void> setRetentionDays(int days) => _apply(_repository.setRetentionDays(days));

  Future<void> setSourceEnabled(int id, bool enabled) => _apply(_repository.setSourceEnabled(id, enabled), sourcesChanged: enabled);

  Future<void> load() async {
    final sources = await _repository.sources();
    final muteWords = await _repository.muteWords();
    final retentionDays = await _repository.retentionDays();
    if (isClosed) return;
    final failure = [sources, muteWords, retentionDays].map((result) => result.fold((failure) => failure, (_) => null)).nonNulls.firstOrNull;
    emit(
      state.copyWith(
        errorMessage: failure?.message,
        isLoading: false,
        muteWords: muteWords.getOrElse(() => state.muteWords),
        retentionDays: retentionDays.getOrElse(() => state.retentionDays),
        sources: sources.getOrElse(() => state.sources),
      ),
    );
  }

  Future<bool> _apply(Future<Either<Failure, Unit>> action, {bool sourcesChanged = false}) async {
    final result = await action;
    if (isClosed) return false;
    final failure = result.fold((failure) => failure, (_) => null);
    if (failure != null) {
      emit(state.copyWith(errorMessage: failure.message));
      return false;
    }
    if (sourcesChanged) emit(state.copyWith(sourcesChanged: true));
    await load();
    return true;
  }
}
