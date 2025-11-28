import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../providers/device_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _ipController;
  late TextEditingController _hrController;
  late TextEditingController _motionController;

  @override
  void initState() {
    super.initState();
    final settings = Provider.of<SettingsProvider>(context, listen: false);
    _ipController = TextEditingController(text: settings.deviceIp);
    _hrController = TextEditingController(text: settings.hrThreshold.toString());
    _motionController = TextEditingController(text: settings.motionThreshold.toString());
  }

  @override
  void dispose() {
    _ipController.dispose();
    _hrController.dispose();
    _motionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: Consumer<SettingsProvider>(
        builder: (context, settings, child) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Device IP Section
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Device Connection',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _ipController,
                        decoration: const InputDecoration(
                          labelText: 'ESP8266 IP Address',
                          hintText: '192.168.1.100',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.wifi),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () async {
                          await settings.setDeviceIp(_ipController.text);
                          Provider.of<DeviceProvider>(context, listen: false)
                              .setDeviceIp(_ipController.text);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('IP address updated')),
                          );
                        },
                        icon: const Icon(Icons.save),
                        label: const Text('Save IP Address'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Thresholds Section
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Alert Thresholds',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _hrController,
                        decoration: const InputDecoration(
                          labelText: 'Heart Rate Threshold (BPM)',
                          hintText: '110',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.favorite),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _motionController,
                        decoration: const InputDecoration(
                          labelText: 'Motion Threshold (m/s²)',
                          hintText: '15.0',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.directions_walk),
                        ),
                        keyboardType: TextInputType.numberWithOptions(decimal: true),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () async {
                          final hr = int.tryParse(_hrController.text) ?? 110;
                          final motion = double.tryParse(_motionController.text) ?? 15.0;
                          
                          await settings.setHrThreshold(hr);
                          await settings.setMotionThreshold(motion);
                          
                          final success = await settings.saveThresholdsToDevice();
                          
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(success
                                  ? 'Thresholds saved to device'
                                  : 'Failed to save thresholds'),
                            ),
                          );
                        },
                        icon: const Icon(Icons.save),
                        label: const Text('Save Thresholds'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Device Info
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Device Information',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      FutureBuilder(
                        future: Provider.of<DeviceProvider>(context, listen: false)
                            .fetchStatus(),
                        builder: (context, snapshot) {
                          // Show device info if available
                          return const Text('Device status will appear here');
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

