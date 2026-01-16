import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_reactive_ble/flutter_reactive_ble.dart';
import 'package:image_to_coreink/ble/ble.dart';
import 'package:image_to_coreink/screen/device_detail_screen.dart';
import 'package:provider/provider.dart';

class DeviceListScreen extends StatelessWidget {
  const DeviceListScreen({
    Key? key,
    required this.data,
  }) : super(key: key);

  final Uint8List data;

  @override
  Widget build(BuildContext context) {
    BleManager ble = context.read<BleManager>();
    return _DeviceList(
      scanner: ble.scanner,
      data: data,
    );
  }
}

class _DeviceList extends StatelessWidget {
  const _DeviceList({
    Key? key,
    required this.scanner,
    required this.data,
  }) : super(key: key);

  final BleScanner scanner;
  final Uint8List data;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<BleScannerState>(
      stream: scanner.state,
      initialData:
          const BleScannerState(discoveredDevices: [], scanIsInProgress: false),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const SizedBox.shrink();
        }
        final BleScannerState state = snapshot.data!;
        final validDevices = state.discoveredDevices
            .where((element) => element.name.contains('m5'))
            .toList(growable: false);
        return Scaffold(
          appBar: AppBar(title: const Text("Device List")),
          floatingActionButton: FloatingActionButton(
            onPressed: () {
              state.scanIsInProgress
                  ? scanner.stopScan()
                  : scanner.startScan([]);
            },
            child: const Icon(Icons.search),
          ),
          body: ListView.separated(
              itemCount: validDevices.length,
              separatorBuilder: (_, __) => const Divider(),
              itemBuilder: ((context, index) {
                final DiscoveredDevice device = validDevices[index];
                return ListTile(
                  leading: const Icon(Icons.bluetooth),
                  title: Text(device.name),
                  subtitle: Text(device.id),
                  trailing: Text(device.rssi.toString()),
                  onTap: () async {
                    scanner.stopScan();
                    await Navigator.push<void>(
                      context,
                      MaterialPageRoute(
                          builder: (_) =>
                              DeviceDetailScreen(device: device, data: data)),
                    );
                  },
                );
              })),
        );
      },
    );
  }
}
