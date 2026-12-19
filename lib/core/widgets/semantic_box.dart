import 'package:flutter/widgets.dart';

class SemanticBox extends StatelessWidget {
  const SemanticBox({
    required this.identifier,
    required this.child,
    this.label,
    this.button = false,
    super.key,
  });

  final String identifier;
  final String? label;
  final bool button;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      identifier: identifier,
      label: label,
      button: button,
      child: child,
    );
  }
}
