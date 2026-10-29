import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:field_app/sync/triggers/connectivity_source.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('none means no link', () {
    expect(
      hasUsableLink(<ConnectivityResult>[ConnectivityResult.none]),
      isFalse,
    );
  });
  test('empty list treated as no link', () {
    expect(hasUsableLink(<ConnectivityResult>[]), isFalse);
  });
  test('wifi or mobile is usable', () {
    expect(
      hasUsableLink(<ConnectivityResult>[ConnectivityResult.wifi]),
      isTrue,
    );
    expect(
      hasUsableLink(<ConnectivityResult>[ConnectivityResult.mobile]),
      isTrue,
    );
  });
}
