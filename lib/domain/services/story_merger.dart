import 'package:headway/domain/entities/feed_catalog.dart';
import 'package:headway/domain/entities/story.dart';
import 'package:headway/domain/entities/story_cluster.dart';

abstract final class StoryMerger {
  static const double _similarity = 0.5;

  static const int _minSharedWords = 3;
  static const int _minWordLength = 3;

  static const Set<String> _stopWords = {'about', 'after', 'and', 'are', 'for', 'from', 'has', 'have', 'into', 'its', 'new', 'over', 'says', 'that', 'the', 'this', 'was', 'will', 'with'};

  static final RegExp _word = RegExp('[a-z0-9]+');

  static List<StoryCluster> merge(List<Story> stories) {
    final sorted = [...stories]..sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
    final groups = <List<Story>>[];
    final groupWords = <Set<String>>[];
    for (final story in sorted) {
      final words = _words(story.title);
      final index = _matchingGroup(groups, groupWords, story, words);
      if (index == null) {
        groups.add([story]);
        groupWords.add(words);
      } else {
        groups[index].add(story);
      }
    }
    return groups.map(_cluster).toList();
  }

  static Set<String> _words(String title) => _word.allMatches(title.toLowerCase()).map((match) => match.group(0)!).where((word) => word.length >= _minWordLength && !_stopWords.contains(word)).toSet();

  static int? _matchingGroup(List<List<Story>> groups, List<Set<String>> groupWords, Story story, Set<String> words) {
    if (words.length < _minSharedWords) return null;
    for (var index = groups.length - 1; index >= 0; index--) {
      if (groups[index].first.publishedAt.difference(story.publishedAt) > FeedCatalog.mergeWindow) return null;
      if (_isSimilar(groupWords[index], words)) return index;
    }
    return null;
  }

  static bool _isSimilar(Set<String> first, Set<String> second) {
    final shared = first.where(second.contains).length;
    return shared >= _minSharedWords && shared / (first.length + second.length - shared) >= _similarity;
  }

  static StoryCluster _cluster(List<Story> group) {
    final lead = group.reduce((best, story) => story.summary.length > best.summary.length ? story : best);
    return StoryCluster(lead: lead, related: group.where((story) => story != lead).toList());
  }
}
