enum LocationAccess { granted, denied, deniedForever }

typedef DeviceFix = ({double lat, double lng, double accuracy});

abstract interface class LocationGateway {
  Future<bool> isServiceEnabled();
  Future<LocationAccess> checkAccess();
  Future<LocationAccess> requestAccess();
  Future<DeviceFix> currentPosition({required Duration timeout});
  Future<bool> openAppSettings();
}

sealed class LocationResult {
  const LocationResult();
}

final class LocationFix extends LocationResult {
  const LocationFix({
    required this.lat,
    required this.lng,
    required this.accuracyMeters,
  });
  final double lat;
  final double lng;
  final double accuracyMeters;
}

final class LocationDenied extends LocationResult {
  const LocationDenied({required this.permanent});
  final bool permanent;
}

final class LocationServiceOff extends LocationResult {
  const LocationServiceOff();
}

final class LocationUnavailable extends LocationResult {
  const LocationUnavailable();
}

/// Asks for the user's location, only when the user taps for it.
final class LocationService {
  LocationService(this._gateway);
  final LocationGateway _gateway;

  Future<LocationResult> current({
    Duration timeout = const Duration(seconds: 15),
  }) async {
    try {
      if (!await _gateway.isServiceEnabled()) {
        return const LocationServiceOff();
      }
      LocationAccess access = await _gateway.checkAccess();
      if (access == LocationAccess.denied) {
        access = await _gateway.requestAccess();
      }
      if (access == LocationAccess.deniedForever) {
        return const LocationDenied(permanent: true);
      }
      if (access == LocationAccess.denied) {
        return const LocationDenied(permanent: false);
      }
      final DeviceFix fix = await _gateway.currentPosition(timeout: timeout);
      final bool valid = fix.lat.isFinite &&
          fix.lng.isFinite &&
          fix.lat >= -90 &&
          fix.lat <= 90 &&
          fix.lng >= -180 &&
          fix.lng <= 180;
      if (!valid) return const LocationUnavailable();
      return LocationFix(
        lat: fix.lat,
        lng: fix.lng,
        accuracyMeters: fix.accuracy.isFinite ? fix.accuracy : 0,
      );
    } on Object {
      return const LocationUnavailable();
    }
  }

  Future<bool> openSettings() async {
    try {
      return await _gateway.openAppSettings();
    } on Object {
      return false;
    }
  }
}
