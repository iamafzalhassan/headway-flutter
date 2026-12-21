import 'package:equatable/equatable.dart';
import 'package:headway/domain/entities/feed_catalog.dart';
import 'package:headway/domain/entities/feed_source.dart';

class SettingsState extends Equatable {
  final bool isLoading;
  final bool sourcesChanged;

  final int retentionDays;

  final String? errorMessage;

  final List<FeedSource> sources;

  final List<String> muteWords;

  const SettingsState({this.isLoading = true, this.sourcesChanged = false, this.retentionDays = FeedCatalog.defaultRetentionDays, this.errorMessage, this.sources = const [], this.muteWords = const []});

  SettingsState copyWith({bool? isLoading, bool? sourcesChanged, int? retentionDays, String? errorMessage, List<FeedSource>? sources, List<String>? muteWords}) => SettingsState(
    isLoading: isLoading ?? this.isLoading,
    sourcesChanged: sourcesChanged ?? this.sourcesChanged,
    retentionDays: retentionDays ?? this.retentionDays,
    errorMessage: errorMessage,
    sources: sources ?? this.sources,
    muteWords: muteWords ?? this.muteWords,
  );

  @override
  List<Object?> get props => [isLoading, sourcesChanged, retentionDays, errorMessage, sources, muteWords];
}
