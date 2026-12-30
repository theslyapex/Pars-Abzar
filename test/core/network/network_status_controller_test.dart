import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:pars_abzar/core/network/network_status_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('NetworkStatusController', () {
    test('reports online when the injected probe succeeds', () async {
      final controller = NetworkStatusController(
        probe: () async => true,
        startImmediately: false,
      );
      await controller.checkNow();

      expect(controller.state, NetworkStatus.online);
      controller.dispose();
    });

    test('reports offline when the injected probe fails', () async {
      final controller = NetworkStatusController(
        probe: () async => false,
        startImmediately: false,
      );
      await controller.checkNow();

      expect(controller.state, NetworkStatus.offline);
      controller.dispose();
    });

    test('does not start overlapping checks', () async {
      final completer = Completer<bool>();
      var calls = 0;
      final controller = NetworkStatusController(probe: () {
        calls++;
        return completer.future;
      });

      await Future<void>.delayed(Duration.zero);
      await controller.checkNow();
      expect(calls, 1);

      completer.complete(true);
      await Future<void>.delayed(Duration.zero);
      expect(controller.state, NetworkStatus.online);
      controller.dispose();
    });

    test('converts an unexpected probe error to offline', () async {
      final controller = NetworkStatusController(
        probe: () async => throw StateError('probe failed'),
        startImmediately: false,
      );
      await controller.checkNow();

      expect(controller.state, NetworkStatus.offline);
      controller.dispose();
    });
  });
}
