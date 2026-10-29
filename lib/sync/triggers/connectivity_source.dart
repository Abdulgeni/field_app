import 'package:connectivity_plus/connectivity_plus.dart';

bool hasUsableLink(List<ConnectivityResult> results) {
  return results.any((ConnectivityResult r) => r != ConnectivityResult.none);
}

abstract interface class ConnectivitySource {
  Future<bool> hasLink();
  Stream<bool> get linkChanges;
}

final class ConnectivityPlusSource implements ConnectivitySource {
  ConnectivityPlusSource({Connectivity? connectivity})
      : _connectivity = connectivity ?? Connectivity();
  final Connectivity _connectivity;

  @override
  Future<bool> hasLink() async {
    return hasUsableLink(await _connectivity.checkConnectivity());
  }

  @override
  Stream<bool> get linkChanges =>
      _connectivity.onConnectivityChanged.map(hasUsableLink);
}
