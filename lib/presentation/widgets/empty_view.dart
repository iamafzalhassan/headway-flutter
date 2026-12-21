import 'package:flutter/material.dart';
import 'package:headway/core/theme/app_spacing.dart';
import 'package:headway/core/theme/theme_context.dart';

class EmptyView extends StatelessWidget {
  const EmptyView({super.key, required this.message, required this.title});

  final String message;
  final String title;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.xxxl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Text(message, style: context.text.bodySmall, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}
