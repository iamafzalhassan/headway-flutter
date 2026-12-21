import 'package:flutter/material.dart';
import 'package:headway/core/theme/app_colors.dart';
import 'package:headway/core/theme/app_spacing.dart';
import 'package:headway/core/theme/theme_context.dart';
import 'package:headway/domain/entities/story_cluster.dart';
import 'package:headway/presentation/widgets/eyebrow.dart';
import 'package:headway/presentation/widgets/story_eyebrow_text.dart';
import 'package:headway/presentation/widgets/story_image.dart';

class HeroStory extends StatelessWidget {
  const HeroStory({super.key, required this.cluster, required this.onTap});

  final StoryCluster cluster;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: SizedBox(
      height: AppSpacing.heroHeight,
      child: Stack(
        fit: StackFit.expand,
        children: [
          StoryImage(url: cluster.lead.imageUrl),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topCenter, colors: [AppColors.transparent, AppColors.imageScrim], end: Alignment.bottomCenter, stops: [0.35, 1]),
            ),
          ),
          Positioned(
            bottom: AppSpacing.xxl,
            left: AppSpacing.lg,
            right: AppSpacing.lg,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Eyebrow(cluster.eyebrowText(DateTime.now()), color: AppColors.onImageMuted, isNew: cluster.isUnread),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  cluster.lead.title,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.headlineMedium?.copyWith(color: AppColors.onImage),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
