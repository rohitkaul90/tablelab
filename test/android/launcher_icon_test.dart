import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// crash-issues-16: `Resources$NotFoundException: Drawable …:mipmap/ic_launcher`
/// → `Unable to find resource ID` while inflating the adaptive icon's
/// foreground.
///
/// Play delivers `drawable-<dpi>/` resources in a per-density config split, but
/// keeps every `mipmap-<dpi>/` in the base APK. An install that carries only the
/// base APK (sideloaded / extracted / restored / run inside an app-cloning
/// container) therefore has `mipmap/ic_launcher` but none of the drawables it
/// points at, and the framework throws as soon as anything loads the app icon.
///
/// `dart run flutter_launcher_icons` regenerates the foreground into
/// `drawable-<dpi>/` and rewrites the XML back to `@drawable/…` — this test
/// fails when that happens, so the files get moved back before shipping.
void main() {
  const res = 'android/app/src/main/res';
  const densities = ['mdpi', 'hdpi', 'xhdpi', 'xxhdpi', 'xxxhdpi'];

  test('adaptive launcher icon only references base-APK resources', () {
    final xml =
        File('$res/mipmap-anydpi-v26/ic_launcher.xml').readAsStringSync();
    expect(
      xml,
      isNot(contains('@drawable/')),
      reason: 'drawable-<dpi> resources live in the density split, which a '
          'base-only install does not have; use @mipmap/ or @color/',
    );
    expect(xml, contains('@mipmap/ic_launcher_foreground'));
  });

  test('foreground exists in every mipmap density and no drawable density', () {
    for (final d in densities) {
      expect(
        File('$res/mipmap-$d/ic_launcher_foreground.png').existsSync(),
        isTrue,
        reason: 'mipmap-$d/ic_launcher_foreground.png is missing',
      );
      expect(
        File('$res/drawable-$d/ic_launcher_foreground.png').existsSync(),
        isFalse,
        reason: 'flutter_launcher_icons was re-run: move '
            'drawable-$d/ic_launcher_foreground.png back to mipmap-$d/',
      );
    }
  });
}
