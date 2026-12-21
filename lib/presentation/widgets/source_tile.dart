import 'package:flutter/material.dart';
import 'package:headway/core/theme/app_spacing.dart';
import 'package:headway/core/theme/theme_context.dart';
import 'package:headway/domain/entities/feed_source.dart';

class SourceTile extends StatelessWidget {
  const SourceTile({super.key, required this.source, required this.onChanged, this.onDelete});

  final FeedSource source;

  final ValueChanged<bool> onChanged;

  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.sm, AppSpacing.xs),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                source.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.w500),
              ),
              Text(Uri.tryParse(source.url)?.host ?? source.url, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.bodySmall),
            ],
          ),
        ),
        if (onDelete != null)
          IconButton(
            color: context.colors.onSurfaceVariant,
            icon: const Icon(Icons.delete_outline_rounded, size: AppSpacing.iconMd),
            onPressed: onDelete,
            tooltip: 'Remove source',
          ),
        Switch(onChanged: onChanged, value: source.enabled),
      ],
    ),
  );
}
