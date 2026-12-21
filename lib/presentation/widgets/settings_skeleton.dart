import 'package:flutter/material.dart';
import 'package:headway/core/theme/app_colors.dart';
import 'package:headway/core/theme/app_spacing.dart';
import 'package:headway/core/theme/theme_context.dart';
import 'package:headway/domain/entities/feed_catalog.dart';
import 'package:headway/domain/entities/news_category.dart';
import 'package:headway/presentation/widgets/section_label.dart';
import 'package:headway/presentation/widgets/skeleton.dart';

class SettingsSkeleton extends StatelessWidget {
  const SettingsSkeleton({super.key});

  static const int _muteWordChips = 4;

  static const TextStyle _hiddenLabel = TextStyle(color: AppColors.transparent);

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.only(bottom: AppSpacing.xxxl),
    children: [
      const SectionLabel('Keep stories for'),
      SkeletonPulse(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Wrap(
            runSpacing: AppSpacing.sm,
            spacing: AppSpacing.sm,
            children: [
              for (final days in FeedCatalog.retentionOptions)
                ChoiceChip(
                  label: Text('$days days', maxLines: 1, overflow: TextOverflow.ellipsis, style: _hiddenLabel),
                  onSelected: (_) {},
                  selected: false,
                ),
            ],
          ),
        ),
      ),
      const SectionLabel('Mute words'),
      const SkeletonPulse(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: TextField(
            decoration: InputDecoration(suffixIcon: SizedBox.square(dimension: kMinInteractiveDimension)),
            readOnly: true,
          ),
        ),
      ),
      SkeletonPulse(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Wrap(
            runSpacing: AppSpacing.sm,
            spacing: AppSpacing.sm,
            children: [
              for (final word in FeedCatalog.defaultMuteWords.take(_muteWordChips))
                Chip(
                  deleteIconColor: AppColors.transparent,
                  label: Text(word, maxLines: 1, overflow: TextOverflow.ellipsis, style: _hiddenLabel),
                  onDeleted: () {},
                ),
            ],
          ),
        ),
      ),
      for (final category in NewsCategory.values) ...[
        SectionLabel(category.label),
        SkeletonPulse(child: Column(children: [for (final _ in FeedCatalog.defaultSources.where((source) => source.category == category)) const _SourceTileSkeleton()])),
      ],
      SkeletonPulse(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ElevatedButton(
            onPressed: () {},
            child: const Text('Add source', maxLines: 1, overflow: TextOverflow.ellipsis, style: _hiddenLabel),
          ),
        ),
      ),
    ],
  );
}

class _SourceTileSkeleton extends StatelessWidget {
  const _SourceTileSkeleton();

  static const double _hostWidthFactor = 0.35;
  static const double _nameWidthFactor = 0.5;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.sm, AppSpacing.xs),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FractionallySizedBox(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: _nameWidthFactor,
                child: Skeleton.text(textStyle: context.text.titleMedium!.copyWith(fontWeight: FontWeight.w500)),
              ),
              FractionallySizedBox(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: _hostWidthFactor,
                child: Skeleton.text(textStyle: context.text.bodySmall!),
              ),
            ],
          ),
        ),
        Switch(onChanged: (_) {}, value: false),
      ],
    ),
  );
}
