import 'package:flutter/material.dart';
import 'package:image_to_coreink/ble/ble.dart';
import 'package:provider/provider.dart';

import 'app.dart';

void main() {
  runApp(
    Provider<BleManager>(
      create: (_) => BleManager(),
      lazy: false,
      child: const App(),
    ),
  );
}
