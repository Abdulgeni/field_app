import 'package:flutter/widgets.dart';

final class SyncLifecycleObserver with WidgetsBindingObserver {
  SyncLifecycleObserver({required this._onResume});

  final void Function() _onResume;

  void attach() => WidgetsBinding.instance.addObserver(this);
  void detach() => WidgetsBinding.instance.removeObserver(this);

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _onResume();
  }
}
