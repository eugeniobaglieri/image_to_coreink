import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_to_coreink/ble/ble.dart';
import 'package:image_to_coreink/screen/device_detail_screen.dart';
import 'package:provider/provider.dart';
import 'package:quick_blue/quick_blue.dart';

class DeviceListScreen extends StatelessWidget {
  const DeviceListScreen({super.key, required this.data});

  final Uint8List data;

  @override
  Widget build(BuildContext context) {
    BleManager ble = context.read<BleManager>();
    return _DeviceList(scanner: ble.scanner, data: data);
  }
}

class _DeviceList extends StatelessWidget {
  const _DeviceList({super.key, required this.scanner, required this.data});

  final BleScanner scanner;
  final Uint8List data;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<BleScannerState>(
      stream: scanner.state,
      initialData: const BleScannerState(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Container();
        }
        final BleScannerState state = snapshot.data!;

        return Scaffold(
          appBar: AppBar(title: const Text("Device List")),
          floatingActionButton: FloatingActionButton(
            onPressed: state.scanInProgress
                ? scanner.stopScan
                : scanner.startScan,
            child: const Icon(Icons.search),
          ),
          body: ListView.separated(
            itemCount: state.discoveredDevices.length,
            separatorBuilder: (_, __) => const Divider(),
            itemBuilder: ((context, index) {
              final BlueScanResult device = state.discoveredDevices[index];
              return ListTile(
                leading: const Icon(Icons.bluetooth),
                title: Text(device.name),
                subtitle: Text(device.deviceId),
                trailing: Text(device.rssi.toString()),
                onTap: () async {
                  scanner.stopScan();
                  await Navigator.push<void>(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          DeviceDetailScreen(device: device, data: data),
                    ),
                  );
                },
              );
            }),
          ),
        );
      },
    );
  }
}
