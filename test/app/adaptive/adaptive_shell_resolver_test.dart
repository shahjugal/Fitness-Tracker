import 'package:fitness_tracker/app/adaptive/adaptive_shell_resolver.dart';
import 'package:fitness_tracker/app/adaptive/ui_profile.dart';
import 'package:fitness_tracker/app/adaptive/viewport_profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final resolver = AdaptiveShellResolver.defaults();

  test('resolves ultraCompact for 320x480 mobile', () {
    const profile = ViewportProfile(
      width: 320,
      height: 480,
      platformClass: PlatformClass.mobile,
      inputMode: InputMode.touch,
      textScaleFactor: 1,
    );
    final shell = resolver.resolve(profile);
    expect(shell.profile, UiProfile.ultraCompact);
    expect(shell.usesRail, isFalse);
  });

  test('resolves compact fallback for standard phone 390x844', () {
    const profile = ViewportProfile(
      width: 390,
      height: 844,
      platformClass: PlatformClass.mobile,
      inputMode: InputMode.touch,
      textScaleFactor: 1,
    );
    final shell = resolver.resolve(profile);
    expect(shell.profile, UiProfile.compact);
    expect(shell.usesRail, isFalse);
  });

  test('resolves compactExpanded for large flagship phone 440x956', () {
    const profile = ViewportProfile(
      width: 440,
      height: 956,
      platformClass: PlatformClass.mobile,
      inputMode: InputMode.touch,
      textScaleFactor: 1,
    );
    final shell = resolver.resolve(profile);
    expect(shell.profile, UiProfile.compactExpanded);
    expect(shell.usesRail, isFalse);
  });

  test('resolves medium rail for tablet 768x1024', () {
    const profile = ViewportProfile(
      width: 768,
      height: 1024,
      platformClass: PlatformClass.mobile,
      inputMode: InputMode.touch,
      textScaleFactor: 1,
    );
    final shell = resolver.resolve(profile);
    expect(shell.profile, UiProfile.medium);
    expect(shell.usesRail, isTrue);
  });

  test('resolves wideDesktop rail for 1440x900 desktop', () {
    const profile = ViewportProfile(
      width: 1440,
      height: 900,
      platformClass: PlatformClass.desktop,
      inputMode: InputMode.pointerAndKeyboard,
      textScaleFactor: 1,
    );
    final shell = resolver.resolve(profile);
    expect(shell.profile, UiProfile.wideDesktop);
    expect(shell.usesRail, isTrue);
  });
}
