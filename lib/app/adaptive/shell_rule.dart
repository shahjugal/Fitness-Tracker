import 'package:fitness_tracker/app/adaptive/ui_profile.dart';
import 'package:fitness_tracker/app/adaptive/viewport_profile.dart';

typedef ShellPredicate = bool Function(ViewportProfile profile);

final class ShellRule {
  const ShellRule({
    required this.id,
    required this.predicate,
    required this.profile,
  });

  final String id;
  final ShellPredicate predicate;
  final UiProfile profile;
}

ShellPredicate allOf(List<ShellPredicate> predicates) =>
    (profile) => predicates.every((predicate) => predicate(profile));

ShellPredicate anyOf(List<ShellPredicate> predicates) =>
    (profile) => predicates.any((predicate) => predicate(profile));

ShellPredicate not(ShellPredicate predicate) =>
    (profile) => !predicate(profile);
