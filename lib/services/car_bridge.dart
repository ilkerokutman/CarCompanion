import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../models/hvac_device.dart';

class CarBridge {
  static const MethodChannel _channel = MethodChannel(
    'heethings.companion/car',
  );

  final HvacDevice device;

  CarBridge(this.device) {
    _setupMethodCallHandler();
    device.addListener(_syncStatusToCar);
  }

  void _setupMethodCallHandler() {
    _channel.setMethodCallHandler((call) async {
      switch (call.method) {
        case 'updateState':
          // Update from Android Auto
          final isOn = call.arguments['isOn'] as bool;
          final targetTemp = call.arguments['targetTemperature'] as double;
          final currentTemp = call.arguments['currentTemperature'] as double;

          // Update device without triggering another sync
          device.removeListener(_syncStatusToCar);
          device.updateFromCar(isOn, targetTemp, currentTemp);
          device.addListener(_syncStatusToCar);
          break;
        case 'adjustTemp':
          final delta = call.arguments['delta'] as double;
          device.adjustTemperature(delta);
          break;
        case 'togglePower':
          device.togglePower();
          break;
        case 'getStatus':
          return device.toMap();
        default:
          throw PlatformException(
            code: 'Unimplemented',
            details: 'Method ${call.method} not implemented',
          );
      }
    });
  }

  void _syncStatusToCar() {
    try {
      _channel.invokeMethod('syncStatus', device.toMap());
    } catch (e) {
      debugPrint('Error syncing to car: $e');
    }
  }

  void dispose() {
    device.removeListener(_syncStatusToCar);
  }
}
