import 'package:flutter/material.dart';
import 'package:headway/core/theme/app_colors.dart';
import 'package:headway/core/theme/app_spacing.dart';
import 'package:headway/core/theme/theme_context.dart';

class BookmarkButton extends StatelessWidget {
  const BookmarkButton({super.key, required this.isBookmarked, this.size = AppSpacing.iconMd, this.color, required this.onPressed});

  final bool isBookmarked;

  final double size;

  final Color? color;

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    color: isBookmarked ? AppColors.accent : color ?? context.colors.onSurfaceVariant,
    icon: Icon(isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded, size: size),
    onPressed: onPressed,
    tooltip: isBookmarked ? 'Remove bookmark' : 'Bookmark',
  );
}
