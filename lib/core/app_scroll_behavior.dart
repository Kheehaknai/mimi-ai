import 'package:flutter/material.dart';

/// App-wide scroll behavior: no glow, no Android 12 stretch, no iOS bounce.
class NoGlowNoBounceScrollBehavior extends MaterialScrollBehavior {
  const NoGlowNoBounceScrollBehavior();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) =>
      child;

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const ClampingScrollPhysics();
}

const double kMinTextScale = 0.9;
const double kMaxTextScale = 1.15;

/// Keeps the system font-size setting from breaking layouts.
Widget clampTextScale(BuildContext context, Widget? child) {
  final mq = MediaQuery.of(context);
  return MediaQuery(
    data: mq.copyWith(
      textScaler: mq.textScaler.clamp(
        minScaleFactor: kMinTextScale,
        maxScaleFactor: kMaxTextScale,
      ),
    ),
    child: child ?? const SizedBox.shrink(),
  );
}
