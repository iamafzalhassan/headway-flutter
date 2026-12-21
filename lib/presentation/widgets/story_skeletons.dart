import 'package:flutter/material.dart';
import 'package:headway/core/theme/app_spacing.dart';
import 'package:headway/core/theme/theme_context.dart';
import 'package:headway/presentation/widgets/skeleton.dart';

class HeroStorySkeleton extends StatelessWidget {
  const HeroStorySkeleton({super.key});

  @override
  Widget build(BuildContext context) => const Skeleton(height: AppSpacing.heroHeight, radius: AppRadius.none);
}

class StoryRowSkeleton extends StatelessWidget {
  const StoryRowSkeleton({super.key});

  static const double _eyebrowWidthFactor = 0.45;
  static const double _lastLineWidthFactor = 0.6;

  @override
  Widget build(BuildContext context) => SkeletonPulse(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.xs, AppSpacing.md),
      child: Row(
        children: [
          const Skeleton(height: AppSpacing.thumbnail, width: AppSpacing.thumbnail),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FractionallySizedBox(
                        alignment: AlignmentDirectional.centerStart,
                        widthFactor: _eyebrowWidthFactor,
                        child: Skeleton.text(textStyle: context.text.labelSmall!),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Skeleton.text(textStyle: context.text.titleMedium!),
                      FractionallySizedBox(
                        alignment: AlignmentDirectional.centerStart,
                        widthFactor: _lastLineWidthFactor,
                        child: Skeleton.text(textStyle: context.text.titleMedium!),
                      ),
                    ],
                  ),
                ),
                const SizedBox.square(
                  dimension: kMinInteractiveDimension,
                  child: Center(
                    child: Skeleton(height: AppSpacing.iconMd, radius: AppRadius.xs, width: AppSpacing.iconMd),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
