import 'package:battery_plus/battery_plus.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:field_app/domain/sync_policy.dart';

/// Reads power and network state for the background sync policy.
///
/// An interface so the runner is testable without platform plugins.
abstract interface class PowerStatusSource {
  Future<PowerSnapshot> read();
}

NetworkKind networkKindFrom(List<ConnectivityResult> results) {
  bool other = false;
  for (final ConnectivityResult result in results) {
    if (result == ConnectivityResult.wifi ||
        result == ConnectivityResult.ethernet) {
      return NetworkKind.wifi;
    }
    if (result != ConnectivityResult.none) other = true;
  }
  return other ? NetworkKind.cellular : NetworkKind.none;
}

bool isChargingState(BatteryState state) {
  return state == BatteryState.charging ||
      state == BatteryState.full ||
      state == BatteryState.connectedNotCharging;
}

/// Production [PowerStatusSource] using battery_plus and
/// connectivity_plus.
final class PlusPowerStatusSource implements PowerStatusSource {
  PlusPowerStatusSource({Battery? battery, Connectivity? connectivity})
    : _battery = battery ?? Battery(),
      _connectivity = connectivity ?? Connectivity();

  final Battery _battery;
  final Connectivity _connectivity;

  @override
  Future<PowerSnapshot> read() async {
    final NetworkKind network = networkKindFrom(
      await _connectivity.checkConnectivity(),
    );
    int? level;
    try {
      final int raw = await _battery.batteryLevel;
      level = raw >= 0 && raw <= 100 ? raw : null;
    } on Object {
      level = null;
    }
    bool charging = false;
    try {
      charging = isChargingState(await _battery.batteryState);
    } on Object {
      charging = false;
    }
    bool saver = false;
    try {
      saver = await _battery.isInBatterySaveMode;
    } on Object {
      saver = false;
    }
    return PowerSnapshot(
      network: network,
      charging: charging,
      batteryPercent: level,
      batterySaver: saver,
    );
  }
}
