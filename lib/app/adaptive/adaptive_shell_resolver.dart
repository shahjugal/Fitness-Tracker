import 'package:fitness_tracker/app/adaptive/shell_rule.dart';
import 'package:fitness_tracker/app/adaptive/ui_profile.dart';
import 'package:fitness_tracker/app/adaptive/viewport_profile.dart';
import 'package:flutter/widgets.dart';

@immutable
final class ResolvedShell {
  const ResolvedShell({required this.ruleId, required this.profile});

  final String ruleId;
  final UiProfile profile;

  bool get usesRail =>
      profile == UiProfile.medium ||
      profile == UiProfile.expanded ||
      profile == UiProfile.wideDesktop;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ResolvedShell &&
          other.ruleId == ruleId &&
          other.profile == profile;

  @override
  int get hashCode => Object.hash(ruleId, profile);
}

final class AdaptiveShellResolver {
  const AdaptiveShellResolver({
    required this.rules,
    this.fallback = UiProfile.compact,
  });

  factory AdaptiveShellResolver.defaults() => AdaptiveShellResolver(
        rules: [
          ShellRule(
            id: 'wide_desktop',
            predicate: allOf([
              (p) => p.width >= 1200,
              (p) => p.inputMode == InputMode.pointerAndKeyboard,
            ]),
            profile: UiProfile.wideDesktop,
          ),
          ShellRule(
            id: 'expanded',
            predicate: (p) => p.width >= 840,
            profile: UiProfile.expanded,
          ),
          ShellRule(
            id: 'medium',
            predicate: (p) => p.width >= 600,
            profile: UiProfile.medium,
          ),
          ShellRule(
            id: 'compact_expanded',
            predicate: allOf([
              (p) => p.width >= 430,
              (p) => p.orientation == Orientation.portrait,
              (p) => p.inputMode == InputMode.touch,
            ]),
            profile: UiProfile.compactExpanded,
          ),
          ShellRule(
            id: 'ultra_compact',
            predicate: (p) => p.width < 360,
            profile: UiProfile.ultraCompact,
          ),
        ],
      );

  final List<ShellRule> rules;
  final UiProfile fallback;

  ResolvedShell resolve(ViewportProfile profile) {
    for (final rule in rules) {
      if (rule.predicate(profile)) {
        return ResolvedShell(ruleId: rule.id, profile: rule.profile);
      }
    }
    return ResolvedShell(ruleId: 'fallback', profile: fallback);
  }
}
