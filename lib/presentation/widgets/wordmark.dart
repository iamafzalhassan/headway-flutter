import 'package:flutter/material.dart';
import 'package:headway/core/theme/app_colors.dart';
import 'package:headway/core/theme/app_spacing.dart';
import 'package:headway/core/theme/theme_context.dart';

class Wordmark extends StatelessWidget {
  const Wordmark({super.key});

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.end,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text('Headway', maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.titleLarge?.copyWith(fontSize: 26, letterSpacing: -0.6)),
      const Padding(
        padding: EdgeInsets.only(bottom: AppSpacing.sm, left: AppSpacing.xxs),
        child: SizedBox.square(
          dimension: AppSpacing.accentDot,
          child: DecoratedBox(
            decoration: BoxDecoration(color: AppColors.accent, shape: BoxShape.circle),
          ),
        ),
      ),
    ],
  );
}
