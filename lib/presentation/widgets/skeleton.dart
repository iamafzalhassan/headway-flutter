import 'package:flutter/material.dart';
import 'package:headway/core/theme/app_spacing.dart';
import 'package:headway/core/theme/theme_context.dart';

class Skeleton extends StatelessWidget {
  const Skeleton({super.key, this.radius = AppRadius.sm, required double this.height, this.width}) : textStyle = null;

  const Skeleton.text({super.key, required TextStyle this.textStyle, this.width = double.infinity}) : height = null, radius = AppRadius.xs;

  static const String _lineGlyph = ' ';

  final double radius;
  final double? height;
  final double? width;

  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    final fill = DecoratedBox(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(radius), color: context.colors.surfaceContainerHighest),
    );
    final textStyle = this.textStyle;
    return SkeletonPulse(
      child: SizedBox(
        height: height,
        width: width,
        child: textStyle == null
            ? fill
            : Stack(
                children: [
                  Text(_lineGlyph, maxLines: 1, style: textStyle),
                  Positioned.fill(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: (textStyle.fontSize ?? AppSpacing.none) * ((textStyle.height ?? 1) - 1) / 2),
                      child: fill,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class SkeletonPulse extends StatelessWidget {
  const SkeletonPulse({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => context.getInheritedWidgetOfExactType<_SkeletonPulseScope>() == null ? _Pulse(child: child) : child;
}

class _Pulse extends StatefulWidget {
  const _Pulse({required this.child});

  final Widget child;

  @override
  State<_Pulse> createState() => _PulseState();
}

class _PulseState extends State<_Pulse> with SingleTickerProviderStateMixin {
  static const double _minOpacity = 0.4;

  static const Duration _breath = Duration(milliseconds: 900);

  late final AnimationController _controller = AnimationController(duration: _breath, lowerBound: _minOpacity, vsync: this);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: IgnorePointer(
      child: FadeTransition(
        opacity: _controller,
        child: _SkeletonPulseScope(child: widget.child),
      ),
    ),
  );
}

class _SkeletonPulseScope extends InheritedWidget {
  const _SkeletonPulseScope({required super.child});

  @override
  bool updateShouldNotify(_SkeletonPulseScope oldWidget) => false;
}
