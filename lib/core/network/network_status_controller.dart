import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum NetworkStatus {
  checking,
  online,
  offline,
}

final networkStatusProvider =
    StateNotifierProvider<NetworkStatusController, NetworkStatus>(
  (ref) => NetworkStatusController(),
);

class NetworkStatusController extends StateNotifier<NetworkStatus>
    with WidgetsBindingObserver {
  NetworkStatusController() : super(NetworkStatus.checking) {
    WidgetsBinding.instance.addObserver(this);
    _pollingTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => checkNow(),
    );
    unawaited(checkNow());
  }

  static const _probeUrls = <String>[
    'https://www.cloudflare.com/cdn-cgi/trace',
    'https://www.microsoft.com/',
  ];

  final HttpClient _client = HttpClient()
    ..connectionTimeout = const Duration(seconds: 4)
    ..idleTimeout = const Duration(seconds: 5);

  late final Timer _pollingTimer;
  bool _isChecking = false;
  bool _disposed = false;

  Future<void> checkNow() async {
    if (_isChecking || _disposed) return;
    _isChecking = true;
    state = NetworkStatus.checking;

    try {
      for (final url in _probeUrls) {
        try {
          final request = await _client
              .headUrl(Uri.parse(url))
              .timeout(const Duration(seconds: 5));
          final response = await request
              .close()
              .timeout(const Duration(seconds: 5));
          await response.drain<void>().timeout(
                const Duration(seconds: 2),
              );
          if (!_disposed) state = NetworkStatus.online;
          return;
        } on Object {
          // A failed endpoint does not imply that the whole internet is down.
          // Try the next independent HTTPS endpoint before reporting offline.
        }
      }
      if (!_disposed) state = NetworkStatus.offline;
    } finally {
      _isChecking = false;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState lifecycleState) {
    if (lifecycleState == AppLifecycleState.resumed) {
      unawaited(checkNow());
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _pollingTimer.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _client.close(force: true);
    super.dispose();
  }
}
