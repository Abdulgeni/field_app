import 'package:battery_plus/battery_plus.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:field_app/data/power/power_status.dart';
import 'package:field_app/domain/sync_policy.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('no interface or only none means no network', () {
    expect(networkKindFrom(<ConnectivityResult>[]), NetworkKind.none);
    expect(
      networkKindFrom(<ConnectivityResult>[ConnectivityResult.none]),
      NetworkKind.none,
    );
  });

  test('Wi-Fi or Ethernet anywhere in the list means Wi-Fi', () {
    expect(
      networkKindFrom(<ConnectivityResult>[ConnectivityResult.wifi]),
      NetworkKind.wifi,
    );
    expect(
      networkKindFrom(<ConnectivityResult>[
        ConnectivityResult.mobile,
        ConnectivityResult.ethernet,
      ]),
      NetworkKind.wifi,
    );
  });

  test('mobile, lone VPN, Bluetooth and other are treated as metered', () {
    for (final ConnectivityResult result in <ConnectivityResult>[
      ConnectivityResult.mobile,
      ConnectivityResult.vpn,
      ConnectivityResult.bluetooth,
      ConnectivityResult.other,
    ]) {
      expect(
        networkKindFrom(<ConnectivityResult>[result]),
        NetworkKind.cellular,
        reason: result.name,
      );
    }
  });

  test('only states with external power count as charging', () {
    expect(isChargingState(BatteryState.charging), isTrue);
    expect(isChargingState(BatteryState.full), isTrue);
    expect(isChargingState(BatteryState.connectedNotCharging), isTrue);
    expect(isChargingState(BatteryState.discharging), isFalse);
    expect(isChargingState(BatteryState.unknown), isFalse);
  });
}
