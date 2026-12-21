import 'package:headway/core/utils/relative_time.dart';
import 'package:headway/domain/entities/story_cluster.dart';

extension StoryEyebrowText on StoryCluster {
  String eyebrowText(DateTime now) => [lead.sourceName, RelativeTime.format(latestAt, now), if (otherSourceCount == 1) '+1 SOURCE', if (otherSourceCount > 1) '+$otherSourceCount SOURCES'].join(' · ');
}
