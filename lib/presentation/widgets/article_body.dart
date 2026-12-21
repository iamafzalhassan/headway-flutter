import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:headway/core/theme/app_spacing.dart';
import 'package:headway/core/theme/theme_context.dart';
import 'package:headway/domain/entities/article_block.dart';
import 'package:headway/domain/entities/story.dart';
import 'package:headway/presentation/cubits/article_cubit.dart';
import 'package:headway/presentation/cubits/article_state.dart';
import 'package:headway/presentation/widgets/skeleton.dart';

class ArticleBody extends StatelessWidget {
  const ArticleBody({super.key, required this.story});

  static const double _lastLineWidthFactor = 0.6;

  static const int _skeletonLinesPerParagraph = 3;
  static const int _skeletonParagraphs = 3;

  final Story story;

  Widget _block(BuildContext context, ArticleBlock block) => switch (block.kind) {
    ArticleBlockKind.heading => Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm, top: AppSpacing.md),
      child: Text(block.text, style: context.text.titleLarge),
    ),
    ArticleBlockKind.listItem => Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('•', style: context.text.bodyLarge),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(block.text, style: context.text.bodyLarge)),
        ],
      ),
    ),
    ArticleBlockKind.paragraph => _paragraph(context, block.text),
    ArticleBlockKind.quote => Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(color: context.colors.outlineVariant, width: AppSpacing.xxs),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.only(left: AppSpacing.lg),
          child: Text(block.text, style: context.text.bodyLarge?.copyWith(fontStyle: FontStyle.italic)),
        ),
      ),
    ),
  };

  Widget _skeleton(BuildContext context) => SkeletonPulse(
    child: Column(
      children: [
        for (var paragraph = 0; paragraph < _skeletonParagraphs; paragraph++)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var line = 0; line < _skeletonLinesPerParagraph; line++)
                  FractionallySizedBox(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: line == _skeletonLinesPerParagraph - 1 ? _lastLineWidthFactor : 1,
                    child: Skeleton.text(textStyle: context.text.bodyLarge!),
                  ),
              ],
            ),
          ),
      ],
    ),
  );

  List<Widget> _summary(BuildContext context) {
    final paragraphs = story.summary.split('\n\n').where((paragraph) => paragraph.isNotEmpty).toList();
    if (paragraphs.isEmpty) return [_note(context, 'This source gives no summary. Open the original to read it.')];
    return [for (final paragraph in paragraphs) _paragraph(context, paragraph)];
  }

  Widget _paragraph(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.md),
    child: Text(text, style: context.text.bodyLarge),
  );

  Widget _note(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.md),
    child: Text(text, style: context.text.bodyMedium?.copyWith(color: context.colors.onSurfaceVariant)),
  );

  @override
  Widget build(BuildContext context) => BlocBuilder<ArticleCubit, ArticleState>(
    builder: (context, state) => SliverList.list(
      children: switch (state.status) {
        ArticleStatus.loaded => [for (final block in state.blocks) _block(context, block)],
        ArticleStatus.loading => [if (story.summary.isNotEmpty) ..._summary(context), _skeleton(context)],
        ArticleStatus.unavailable => [..._summary(context), _note(context, "The full article isn't available from this source.")],
        ArticleStatus.failed => [
          ..._summary(context),
          _note(context, 'Could not load the full article. Check your connection.'),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: () => context.read<ArticleCubit>().load(story),
              child: const Text('Try again', maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          ),
        ],
      },
    ),
  );
}
