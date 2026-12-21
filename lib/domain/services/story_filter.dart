import 'package:headway/domain/entities/story.dart';

class StoryFilter {
  static final RegExp _wordCharacter = RegExp('[A-Za-z0-9]');

  final List<RegExp> _patterns;

  StoryFilter(List<String> muteWords) : _patterns = muteWords.map((word) => word.trim()).where((word) => word.isNotEmpty).map(_pattern).toList();

  bool isMuted(Story story) => _patterns.any((pattern) => pattern.hasMatch(story.title));

  static RegExp _pattern(String word) {
    final prefix = _wordCharacter.hasMatch(word[0]) ? '(?<![A-Za-z0-9])' : '';
    final suffix = _wordCharacter.hasMatch(word[word.length - 1]) ? '(?![A-Za-z0-9])' : '';
    return RegExp('$prefix${RegExp.escape(word)}$suffix', caseSensitive: false);
  }
}
