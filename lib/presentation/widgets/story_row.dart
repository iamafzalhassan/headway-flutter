import 'package:flutter/material.dart';
import 'package:headway/core/theme/app_spacing.dart';
import 'package:headway/core/theme/theme_context.dart';
import 'package:headway/domain/entities/story_cluster.dart';
import 'package:headway/presentation/widgets/bookmark_button.dart';
import 'package:headway/presentation/widgets/eyebrow.dart';
import 'package:headway/presentation/widgets/story_eyebrow_text.dart';
import 'package:headway/presentation/widgets/story_image.dart';

class StoryRow extends StatelessWidget {
  const StoryRow({super.key, required this.cluster, required this.onBookmark, required this.onTap});

  final StoryCluster cluster;

  final VoidCallback onBookmark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.xs, AppSpacing.md),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: SizedBox.square(
              dimension: AppSpacing.thumbnail,
              child: StoryImage(url: cluster.lead.imageUrl),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Eyebrow(cluster.eyebrowText(DateTime.now()), isNew: cluster.isUnread),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        cluster.lead.title,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleMedium?.copyWith(color: cluster.isUnread ? null : context.colors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                BookmarkButton(isBookmarked: cluster.lead.isBookmarked, onPressed: onBookmark),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
