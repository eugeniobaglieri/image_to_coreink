import 'package:flutter/material.dart';
import 'package:image_to_coreink/ble/ble_manager.dart';
import 'package:provider/provider.dart';
import 'screen/screen.dart';

class App extends StatelessWidget {
  const App({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return Provider<BleManager>(
      dispose: (_, ble) => ble.dispose(),
      create: (_) => BleManager(),
      child: MaterialApp(
        title: 'Flutter Demo',
        theme: ThemeData(
          primarySwatch: Colors.blue,
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
