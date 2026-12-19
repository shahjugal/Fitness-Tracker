import 'package:fitness_tracker/app/adaptive/adaptive_shell_resolver.dart';
import 'package:fitness_tracker/app/adaptive/viewport_profile.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

typedef AdaptiveWidgetBuilder = Widget Function(
  BuildContext context,
  ResolvedShell shell,
);

class AdaptiveBuilder extends StatefulWidget {
  const AdaptiveBuilder({
    required this.builder,
    this.resolver,
    this.experimentTreatment,
    super.key,
  });

  final AdaptiveWidgetBuilder builder;
  final AdaptiveShellResolver? resolver;
  final String? experimentTreatment;

  @override
  State<AdaptiveBuilder> createState() => _AdaptiveBuilderState();
}

class _AdaptiveBuilderState extends State<AdaptiveBuilder> {
  late final AdaptiveShellResolver _resolver =
      widget.resolver ?? AdaptiveShellResolver.defaults();
  ResolvedShell? _cachedShell;
  Widget? _cachedChild;

  @override
  void didUpdateWidget(covariant AdaptiveBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.builder != widget.builder ||
        oldWidget.resolver != widget.resolver ||
        oldWidget.experimentTreatment != widget.experimentTreatment) {
      _cachedChild = null;
    }
  }

  PlatformClass _platformClass() {
    if (kIsWeb) return PlatformClass.web;
    return switch (defaultTargetPlatform) {
      TargetPlatform.android || TargetPlatform.iOS => PlatformClass.mobile,
      TargetPlatform.macOS ||
      TargetPlatform.windows ||
      TargetPlatform.linux ||
      TargetPlatform.fuchsia =>
        PlatformClass.desktop,
    };
  }

  InputMode _inputMode(PlatformClass platform) =>
      platform == PlatformClass.mobile
          ? InputMode.touch
          : InputMode.pointerAndKeyboard;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final platform = _platformClass();
        final profile = ViewportProfile(
          width: constraints.maxWidth,
          height: constraints.maxHeight,
          platformClass: platform,
          inputMode: _inputMode(platform),
          textScaleFactor: MediaQuery.textScalerOf(context).scale(1),
          experimentTreatment: widget.experimentTreatment,
        );
        final resolved = _resolver.resolve(profile);
        final cached = _cachedChild;
        if (_cachedShell != resolved || cached == null) {
          final nextChild = widget.builder(context, resolved);
          _cachedShell = resolved;
          _cachedChild = nextChild;
          return nextChild;
        }
        return cached;
      },
    );
  }
}
