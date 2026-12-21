import 'package:flutter/material.dart';
import 'package:headway/core/theme/app_colors.dart';
import 'package:headway/core/theme/app_spacing.dart';
import 'package:headway/core/theme/theme_context.dart';

class Eyebrow extends StatelessWidget {
  const Eyebrow(this.text, {super.key, this.isNew = false, this.color});

  final bool isNew;

  final String text;

  final Color? color;

  @override
  Widget build(BuildContext context) {
    final style = context.text.labelSmall?.copyWith(color: color);
    return Row(
      children: [
        if (isNew) ...[
          DecoratedBox(
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(AppRadius.pill), color: AppColors.accent),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xxs),
              child: Text(
                'NEW',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: style?.copyWith(color: AppColors.onAccent, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
        Flexible(
          child: Text(text.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: style),
        ),
      ],
    );
  }
}
