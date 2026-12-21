import 'package:flutter/material.dart';
import 'package:headway/core/theme/app_spacing.dart';
import 'package:headway/core/theme/theme_context.dart';

class UnreadFilterBar extends StatelessWidget {
  const UnreadFilterBar({super.key, required this.showUnreadOnly, required this.unreadCount, required this.onMarkAllRead, required this.onToggle});

  final bool showUnreadOnly;

  final int unreadCount;

  final VoidCallback onMarkAllRead;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.sm, AppSpacing.md),
    child: Row(
      children: [
        _Pill(isSelected: !showUnreadOnly, label: 'All', onTap: showUnreadOnly ? onToggle : null),
        const SizedBox(width: AppSpacing.sm),
        _Pill(isSelected: showUnreadOnly, label: unreadCount == 0 ? 'Unread' : 'Unread (${unreadCount > 99 ? '99+' : unreadCount})', onTap: showUnreadOnly ? null : onToggle),
        const Spacer(),
        Visibility(
          maintainAnimation: true,
          maintainSize: true,
          maintainState: true,
          visible: unreadCount > 0,
          child: TextButton(
            onPressed: onMarkAllRead,
            style: TextButton.styleFrom(foregroundColor: context.colors.onSurfaceVariant),
            child: const Text('Mark all read', maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ),
      ],
    ),
  );
}

class _Pill extends StatelessWidget {
  const _Pill({required this.isSelected, required this.label, required this.onTap});

  final bool isSelected;

  final String label;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: isSelected ? context.colors.onSurface : context.colors.surfaceContainerHighest,
    shape: const StadiumBorder(),
    child: InkWell(
      customBorder: const StadiumBorder(),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.bodyMedium?.copyWith(color: isSelected ? context.colors.surface : context.colors.onSurface, fontWeight: FontWeight.w500),
        ),
      ),
    ),
  );
}
