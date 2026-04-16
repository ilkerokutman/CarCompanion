import 'package:flutter/material.dart';
import 'models/hvac_device.dart';
import 'services/car_bridge.dart';
import 'widgets/hvac_card.dart';

void main() {
  runApp(const HvacCompanionApp());
}

class HvacCompanionApp extends StatelessWidget {
  const HvacCompanionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Heater Companion',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepOrange,
          brightness: Brightness.light,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepOrange,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.system,
      home: const HvacHomePage(),
    );
  }
}

class HvacHomePage extends StatefulWidget {
  const HvacHomePage({super.key});

  @override
  State<HvacHomePage> createState() => _HvacHomePageState();
}

class _HvacHomePageState extends State<HvacHomePage> {
  late final HvacDevice _device;
  late final CarBridge _carBridge;

  @override
  void initState() {
    super.initState();
    _device = HvacDevice();
    _carBridge = CarBridge(_device);
    _device.addListener(_onDeviceUpdate);
  }

  void _onDeviceUpdate() {
    setState(() {});
  }

  @override
  void dispose() {
    _device.removeListener(_onDeviceUpdate);
    _carBridge.dispose();
    _device.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Heater Companion'),
        centerTitle: true,
        elevation: 0,
      ),
      body: Center(
        child: SingleChildScrollView(child: HvacCard(device: _device)),
      ),
    );
  }
}
