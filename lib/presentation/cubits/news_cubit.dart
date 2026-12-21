import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:headway/domain/entities/news_category.dart';
import 'package:headway/domain/entities/story_cluster.dart';
import 'package:headway/domain/repositories/news_repository.dart';
import 'package:headway/presentation/cubits/news_state.dart';

class NewsCubit extends Cubit<NewsState> {
  final NewsRepository _repository;

  bool _isFetching = false;

  int _version = 0;

  Future<void>? _pending;

  NewsCubit(this._repository) : super(const NewsState());

  Future<void> load() => refreshIfStale();

  Future<void> markCategoryRead(NewsCategory category) async {
    final links = {
      for (final cluster in state.clusters[category] ?? const <StoryCluster>[])
        if (cluster.isUnread) ...cluster.links,
    };
    if (links.isEmpty) return;
    final result = await _repository.markRead(links.toList());
    result.fold((failure) => emit(state.copyWith(errorMessage: failure.message)), (_) => _updateClusters((cluster) => cluster.links.any(links.contains) ? cluster.asRead() : cluster));
  }

  Future<void> markRead(StoryCluster cluster) async {
    if (!cluster.isUnread) return;
    if (state.showUnreadOnly) emit(state.copyWith(keptLinks: {...state.keptLinks, cluster.lead.link}));
    final result = await _repository.markRead(cluster.links);
    result.fold((failure) => emit(state.copyWith(errorMessage: failure.message)), (_) => _updateClusters((item) => item.links.contains(cluster.lead.link) ? item.asRead() : item));
  }

  Future<void> refresh() => _refresh(force: true);

  Future<void> reload() => _show();

  Future<bool> setBookmarked(String link, bool isBookmarked) async {
    final result = await _repository.setBookmarked(link, isBookmarked);
    return result.fold(
      (failure) {
        emit(state.copyWith(errorMessage: failure.message));
        return false;
      },
      (_) {
        _updateClusters((cluster) => cluster.withBookmark(link, isBookmarked));
        return true;
      },
    );
  }

  void toggleUnreadOnly() => emit(state.copyWith(keptLinks: const {}, showUnreadOnly: !state.showUnreadOnly));

  Future<void> refreshIfStale() => _refresh(force: false);

  void _updateClusters(StoryCluster Function(StoryCluster cluster) transform) {
    _version++;
    final clusters = <NewsCategory, List<StoryCluster>>{};
    for (final MapEntry(:key, :value) in state.clusters.entries) {
      final updated = value.map(transform).toList();
      clusters[key] = updated.indexed.every((entry) => identical(entry.$2, value[entry.$1])) ? value : updated;
    }
    emit(state.copyWith(clusters: clusters));
  }

  Future<void> _refresh({required bool force}) {
    final pending = _pending;
    if (pending != null) return force && !_isFetching ? pending.then((_) => _refresh(force: true)) : pending;
    final run = _runRefresh(force);
    _pending = run;
    return run.whenComplete(() {
      _pending = null;
      _isFetching = false;
    });
  }

  Future<void> _runRefresh(bool force) async {
    if (!force && !(await _repository.isStale()).getOrElse(() => true)) return _show(endsLoading: true);
    _isFetching = true;
    emit(state.copyWith(isLoading: force ? null : true, isRefreshing: true, keptLinks: force ? const {} : null));
    String? errorMessage;
    try {
      final result = await _repository.refresh(force: force);
      errorMessage = result.fold((failure) => failure.message, (_) => null);
    } finally {
      await _show(endsLoading: true);
      if (!isClosed) emit(state.copyWith(errorMessage: errorMessage, isRefreshing: false));
    }
    unawaited(_fillPageDetails());
  }

  Future<void> _fillPageDetails() async {
    final result = await _repository.fillPageDetails();
    if (result.getOrElse(() => 0) > 0) await _show();
  }

  Future<void> _show({bool endsLoading = false}) async {
    final version = _version;
    final result = await _repository.clusters();
    if (isClosed) return;
    if (version != _version) return _show(endsLoading: endsLoading);
    final isLoading = endsLoading ? false : null;
    result.fold((failure) => emit(state.copyWith(errorMessage: failure.message, isLoading: isLoading)), (clusters) => emit(state.copyWith(clusters: clusters, isLoading: isLoading)));
  }
}
