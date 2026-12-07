import 'package:material_ui/material_ui.dart';
import 'package:app_monitor_bpm_vo2/monitor_screen.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Health Telemetry Monitor',
      home: MonitorScreen(
        wsUrl: 'ws://127.0.0.1:8000/ws/test',
      )
    );
  }
}
