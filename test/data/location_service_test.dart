import 'package:field_app/data/location/location_service.dart';
import 'package:flutter_test/flutter_test.dart';

final class FakeGateway implements LocationGateway {
  bool serviceEnabled = true;
  LocationAccess access = LocationAccess.granted;
  LocationAccess accessAfterRequest = LocationAccess.granted;
  DeviceFix fix = (lat: 9.03, lng: 38.74, accuracy: 12);
  Object? failure;
  int requests = 0;
  int positionCalls = 0;
  bool settingsOpened = false;

  @override
  Future<bool> isServiceEnabled() async => serviceEnabled;

  @override
  Future<LocationAccess> checkAccess() async => access;

  @override
  Future<LocationAccess> requestAccess() async {
    requests++;
    return accessAfterRequest;
  }

  @override
  Future<DeviceFix> currentPosition({required Duration timeout}) async {
    positionCalls++;
    final Object? error = failure;
    if (error != null) throw error;
    return fix;
  }

  @override
  Future<bool> openAppSettings() async {
    settingsOpened = true;
    return true;
  }
}

void main() {
  late FakeGateway gateway;
  late LocationService service;

  setUp(() {
    gateway = FakeGateway();
    service = LocationService(gateway);
  });

  test('with permission and services on, one fix is returned', () async {
    final LocationResult result = await service.current();
    expect(result, isA<LocationFix>());
    final LocationFix fix = result as LocationFix;
    expect(fix.lat, 9.03);
    expect(gateway.requests, 0);
    expect(gateway.positionCalls, 1);
  });

  test(
    'switched-off services are reported without asking permission',
    () async {
      gateway.serviceEnabled = false;
      expect(await service.current(), isA<LocationServiceOff>());
      expect(gateway.requests, 0);
    },
  );

  test('not-yet-granted permission is requested once then used', () async {
    gateway
      ..access = LocationAccess.denied
      ..accessAfterRequest = LocationAccess.granted;
    expect(await service.current(), isA<LocationFix>());
    expect(gateway.requests, 1);
  });

  test('refused request is a non-permanent denial', () async {
    gateway
      ..access = LocationAccess.denied
      ..accessAfterRequest = LocationAccess.denied;
    final LocationResult result = await service.current();
    expect(result, isA<LocationDenied>());
    expect((result as LocationDenied).permanent, isFalse);
  });

  test('permanently blocked permission is not requested again', () async {
    gateway.access = LocationAccess.deniedForever;
    final LocationResult result = await service.current();
    expect((result as LocationDenied).permanent, isTrue);
    expect(gateway.requests, 0);
  });

  test('failing position read is "unavailable"', () async {
    gateway.failure = Exception('timeout');
    expect(await service.current(), isA<LocationUnavailable>());
  });

  test('invalid device position is "unavailable"', () async {
    gateway.fix = (lat: 123.0, lng: 0.0, accuracy: 5);
    expect(await service.current(), isA<LocationUnavailable>());
  });

  test('opening settings is delegated and never throws', () async {
    expect(await service.openSettings(), isTrue);
    expect(gateway.settingsOpened, isTrue);
  });
}
