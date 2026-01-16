import 'package:flutter_reactive_ble/flutter_reactive_ble.dart';

import 'ble_device_connector.dart';
import 'ble_device_interactor.dart';
import 'ble_logger.dart';
import 'ble_scanner.dart';

class BleManager {
  BleManager();
  late final _ble = FlutterReactiveBle();
  late final bleLogger = BleLogger(ble: _ble);

  late final BleScanner scanner = BleScanner(
    ble: _ble,
    logMessage: bleLogger.addToLog,
  );

  late final BleDeviceConnector connector = BleDeviceConnector(
    ble: _ble,
    logMessage: bleLogger.addToLog,
  );

  late final BleDeviceInteractor interactor = BleDeviceInteractor(
    bleDiscoverServices: (deviceId) async {
      await _ble.discoverAllServices(deviceId);
      return _ble.getDiscoveredServices(deviceId);
    },
    readCharacteristic: _ble.readCharacteristic,
    writeWithResponse: _ble.writeCharacteristicWithResponse,
    writeWithOutResponse: _ble.writeCharacteristicWithoutResponse,
    subscribeToCharacteristic: _ble.subscribeToCharacteristic,
    logMessage: bleLogger.addToLog,
  );

  void dispose() {
    scanner.dispose();
    connector.dispose();
  }
}
