import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The only permissions the main manifest may declare, each with the
/// reason it exists. Adding a permission means adding it here, with a
/// reason, in the same change.
const Map<String, String> approvedPermissions = <String, String>{
  'android.permission.INTERNET':
      'sync, server ping, map tiles, speech service (may use remote services)',
  'android.permission.ACCESS_FINE_LOCATION':
      '"use my location" on the map and for offline area download',
  'android.permission.ACCESS_COARSE_LOCATION':
      'approximate location fallback required alongside fine location',
  'android.permission.RECORD_AUDIO': 'dictation',
  'android.permission.BLUETOOTH_CONNECT': 'dictation via a Bluetooth headset',
};

/// Permissions that must never appear: they would change the app's privacy
/// story. If one is ever needed, remove it here deliberately.
const List<String> deniedPermissions = <String>[
  'android.permission.ACCESS_BACKGROUND_LOCATION',
  'android.permission.READ_CONTACTS',
  'android.permission.READ_PHONE_STATE',
  'android.permission.READ_EXTERNAL_STORAGE',
  'android.permission.WRITE_EXTERNAL_STORAGE',
  'android.permission.CAMERA',
  'android.permission.SYSTEM_ALERT_WINDOW',
];

String _read(String path) {
  final File file = File(path);
  expect(
    file.existsSync(),
    isTrue,
    reason: '$path not found (run the tests from the project root)',
  );
  return file.readAsStringSync().replaceAll(RegExp(r'<!--[\s\S]*?-->'), '');
}

String mainManifest() => _read('android/app/src/main/AndroidManifest.xml');

List<String> declaredPermissions(String xml) {
  return RegExp(r'<uses-permission\s[^>]*?android:name\s*=\s*"([^"]+)"')
      .allMatches(xml)
      .map((RegExpMatch m) => m.group(1) ?? '')
      .toList();
}

void main() {
  test('the main manifest is present and structurally sane', () {
    final String xml = mainManifest();

    expect(
      xml,
      contains('xmlns:android="http://schemas.android.com/apk/res/android"'),
    );
    expect('<manifest'.allMatches(xml), hasLength(1));
    expect('</manifest>'.allMatches(xml), hasLength(1));
    expect('<application'.allMatches(xml), hasLength(1));
    expect('</application>'.allMatches(xml), hasLength(1));
  });

  test('it declares exactly the approved permissions, each exactly once', () {
    final List<String> declared = declaredPermissions(mainManifest());

    expect(declared.toSet(), approvedPermissions.keys.toSet());
    expect(
      declared.length,
      declared.toSet().length,
      reason: 'a permission is declared twice',
    );
  });

  test('none of the denied permissions is declared', () {
    final Set<String> declared = declaredPermissions(mainManifest()).toSet();

    for (final String denied in deniedPermissions) {
      expect(declared, isNot(contains(denied)), reason: denied);
    }
  });

  test('permissions are declared outside the application element', () {
    final String xml = mainManifest();
    final int application = xml.indexOf('<application');

    for (final RegExpMatch match in RegExp(
      r'<uses-permission\s',
    ).allMatches(xml)) {
      expect(match.start, lessThan(application));
    }
  });

  test('the speech recognition service query is declared, and the text '
      'processing query Flutter needs is still there', () {
    final String xml = mainManifest();
    final RegExpMatch? queries = RegExp(r'<queries>([\s\S]*?)</queries>')
        .firstMatch(xml);

    expect(queries, isNotNull);
    final String block = queries?.group(1) ?? '';
    expect(block, contains('android.speech.RecognitionService'));
    expect(block, contains('android.intent.action.PROCESS_TEXT'));
  });

  test('backups are disabled (the app holds field data and key material)', () {
    expect(mainManifest(), contains('android:allowBackup="false"'));
  });

  test('there is exactly one exported launcher activity', () {
    final String xml = mainManifest();

    expect('android.intent.category.LAUNCHER'.allMatches(xml), hasLength(1));
    expect('android:exported="true"'.allMatches(xml), hasLength(1));
    expect(xml, contains('android:name=".MainActivity"'));
  });

  test('the debug and profile manifests only add approved permissions', () {
    for (final String flavor in <String>['debug', 'profile']) {
      final File file = File('android/app/src/$flavor/AndroidManifest.xml');
      if (!file.existsSync()) {
        continue;
      }
      final String xml = file.readAsStringSync().replaceAll(
        RegExp(r'<!--[\s\S]*?-->'),
        '',
      );

      expect(
        declaredPermissions(xml)
            .toSet()
            .difference(approvedPermissions.keys.toSet()),
        isEmpty,
        reason: '$flavor manifest declares an unapproved permission',
      );
    }
  });
}
