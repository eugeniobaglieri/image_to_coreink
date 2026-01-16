import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_reactive_ble/flutter_reactive_ble.dart';
import 'package:provider/provider.dart';

import 'package:image_to_coreink/ble/ble.dart';

class DeviceDetailScreen extends StatelessWidget {
  const DeviceDetailScreen({
    Key? key,
    required this.device,
    required this.data,
  }) : super(key: key);

  final DiscoveredDevice device;
  final Uint8List data;

  @override
  Widget build(BuildContext context) {
    BleManager ble = context.read<BleManager>();
    return _DeviceDetail(
      data: data,
      device: device,
      connector: ble.connector,
      interactor: ble.interactor,
    );
  }
}

class _DeviceDetail extends StatefulWidget {
  const _DeviceDetail({
    Key? key,
    required this.connector,
    required this.interactor,
    required this.device,
    required this.data,
  }) : super(key: key);

  final BleDeviceConnector connector;
  final BleDeviceInteractor interactor;
  final DiscoveredDevice device;
  final Uint8List data;

  @override
  State<_DeviceDetail> createState() => _DeviceDetailState();
}

class _DeviceDetailState extends State<_DeviceDetail> {
  StreamSubscription<ConnectionStateUpdate>? _connectionSubscription;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      _connect();
    });
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        _disconnect();
        return true;
      },
      child: Scaffold(
        appBar: AppBar(title: Text(widget.device.name)),
        body: StreamBuilder<ConnectionStateUpdate>(
          stream: widget.connector.state,
          builder: (context, snapshot) {
            final ConnectionStateUpdate state = snapshot.data ??
                const ConnectionStateUpdate(
                  deviceId: '',
                  connectionState: DeviceConnectionState.disconnected,
                  failure: null,
                );
            if (state.connectionState != DeviceConnectionState.connected) {
              return const Center(child: Text("Not Connected"));
            }
            return const Text('Sending');
          },
        ),
      ),
    );
  }

  void _connect() {
    _connectionSubscription = widget.connector.state.listen((state) {
      if (state.connectionState != DeviceConnectionState.connected) return;
      widget.interactor.discoverServices(state.deviceId).then((services) {
        final characteristic = QualifiedCharacteristic(
            characteristicId: Uuid.parse('1A2B'),
            serviceId: Uuid.parse('999A'),
            deviceId: state.deviceId);
        widget.interactor
            .writeCharacterisiticWithResponse(characteristic, widget.data.toList(growable: false));
      });
    });

    widget.connector.connect(widget.device.id);
  }

  void _disconnect() {
    _connectionSubscription?.cancel();
    _connectionSubscription = null;
    widget.connector.disconnect(widget.device.id);
  }
}
