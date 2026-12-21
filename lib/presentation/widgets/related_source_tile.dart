import 'package:flutter/material.dart';
import 'package:headway/core/theme/app_colors.dart';
import 'package:headway/core/theme/app_spacing.dart';
import 'package:headway/core/theme/theme_context.dart';
import 'package:headway/domain/entities/story.dart';

class RelatedSourceTile extends StatelessWidget {
  const RelatedSourceTile({super.key, required this.number, required this.story, required this.onTap});

  final int number;

  final Story story;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: AppSpacing.markerWidth,
            child: Text(
              number.toString().padLeft(2, '0'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.titleMedium?.copyWith(color: AppColors.accent),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(story.sourceName.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.labelSmall),
                const SizedBox(height: AppSpacing.xxs),
                Text(story.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: context.text.bodyMedium),
              ],
            ),
          ),
          Icon(Icons.north_east_rounded, color: context.colors.onSurfaceVariant, size: AppSpacing.iconSm),
        ],
      ),
    ),
  );
}
