import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:headway/core/theme/app_spacing.dart';
import 'package:headway/core/theme/theme_context.dart';
import 'package:headway/presentation/widgets/skeleton.dart';

class StoryImage extends StatelessWidget {
  const StoryImage({super.key, this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    final placeholder = ColoredBox(color: context.colors.surfaceContainerHighest);
    final imageUrl = url;
    if (imageUrl == null) return placeholder;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite ? (constraints.maxWidth * MediaQuery.devicePixelRatioOf(context)).round() : null;
        return CachedNetworkImage(
          errorWidget: (_, _, _) => placeholder,
          fadeInDuration: Durations.short4,
          fit: BoxFit.cover,
          imageUrl: imageUrl,
          maxWidthDiskCache: width,
          memCacheWidth: width,
          placeholder: (_, _) => const Skeleton(height: double.infinity, radius: AppRadius.none, width: double.infinity),
        );
      },
    );
  }
}
