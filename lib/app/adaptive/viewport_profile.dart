import 'package:flutter/widgets.dart';

enum PlatformClass { mobile, desktop, web }

enum InputMode { touch, pointerAndKeyboard }

@immutable
final class ViewportProfile {
  const ViewportProfile({
    required this.width,
    required this.height,
    required this.platformClass,
    required this.inputMode,
    required this.textScaleFactor,
    this.experimentTreatment,
  });

  final double width;
  final double height;
  final PlatformClass platformClass;
  final InputMode inputMode;
  final double textScaleFactor;
  final String? experimentTreatment;

  double get shortestSide => width < height ? width : height;
  double get longestSide => width > height ? width : height;
  double get aspectRatio => height == 0 ? 1 : width / height;
  Orientation get orientation =>
      width >= height ? Orientation.landscape : Orientation.portrait;
}
