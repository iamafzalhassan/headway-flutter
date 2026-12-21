import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:headway/core/theme/app_colors.dart';
import 'package:headway/core/theme/app_spacing.dart';
import 'package:headway/core/theme/theme_context.dart';
import 'package:headway/domain/entities/news_category.dart';
import 'package:headway/presentation/cubits/news_cubit.dart';
import 'package:headway/presentation/cubits/news_state.dart';

class CategoryTabBar extends StatelessWidget implements PreferredSizeWidget {
  const CategoryTabBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kTextTabBarHeight);

  @override
  Widget build(BuildContext context) => BlocBuilder<NewsCubit, NewsState>(
    buildWhen: (previous, current) => previous.clusters != current.clusters,
    builder: (context, state) => TabBar(
      dividerColor: AppColors.transparent,
      indicator: const UnderlineTabIndicator(
        borderSide: BorderSide(color: AppColors.accent, width: AppSpacing.tabIndicatorHeight),
      ),
      indicatorSize: TabBarIndicatorSize.label,
      isScrollable: true,
      labelColor: context.colors.onSurface,
      labelPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      labelStyle: context.text.titleMedium,
      overlayColor: const WidgetStatePropertyAll(AppColors.transparent),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      tabAlignment: TabAlignment.start,
      tabs: [
        for (final category in NewsCategory.values)
          Tab(
            child: _TabLabel(count: state.unreadCount(category), label: category.label),
          ),
      ],
      unselectedLabelColor: context.colors.onSurfaceVariant,
      unselectedLabelStyle: context.text.titleMedium?.copyWith(fontWeight: FontWeight.w500),
    ),
  );
}

class _TabLabel extends StatelessWidget {
  const _TabLabel({required this.count, required this.label});

  final int count;

  final String label;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      if (count > 0)
        Padding(
          padding: const EdgeInsets.only(left: AppSpacing.xxs),
          child: Text(
            count > 99 ? '99+' : '$count',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.labelSmall?.copyWith(color: AppColors.accent, fontWeight: FontWeight.w700, letterSpacing: 0),
          ),
        ),
    ],
  );
}
