import 'package:fitness_tracker/l10n/generated/app_localizations.dart';
import 'package:flutter/widgets.dart';

extension L10nContextX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
