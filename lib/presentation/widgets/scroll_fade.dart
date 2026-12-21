import 'package:flutter/material.dart';
import 'package:headway/core/theme/app_spacing.dart';

class ScrollFade extends StatelessWidget {
  const ScrollFade({super.key, required this.isVisible});

  static const Duration _duration = Duration(milliseconds: 200);

  final bool isVisible;

  @override
  Widget build(BuildContext context) {
    final background = Theme.of(context).scaffoldBackgroundColor;
    return IgnorePointer(
      child: AnimatedOpacity(
        duration: _duration,
        opacity: isVisible ? 1 : 0,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topCenter, colors: [background.withValues(alpha: 0), background], end: Alignment.bottomCenter),
          ),
          height: AppSpacing.scrollFade,
        ),
      ),
    );
  }
}
