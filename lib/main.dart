import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:app_monitor_bpm_vo2/health_monitor_widget.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: Text('Monitor Detak Jantung')),
        body: const Center(
          child: HealthMonitorWidget(
            wsUrl: 'ws://127.0.0.1:8000/ws/test',
          ),
        ),
      ),
    );
  }
}
