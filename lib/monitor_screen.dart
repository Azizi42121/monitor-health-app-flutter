import 'package:material_ui/material_ui.dart';
import 'health_telemetry.dart';
import 'websocket_service.dart';
import 'sensor_metric_card.dart';

class MonitorScreen extends StatefulWidget {
  final String wsUrl;

  const MonitorScreen({
    super.key,
    this.wsUrl = 'ws://192.168.1.10:8000/ws/health-monitor',
  });

  @override
  State<MonitorScreen> createState() => _MonitorScreenState();
}

class _MonitorScreenState extends State<MonitorScreen> {
  late final WebSocketService _wsService;

  @override
  void initState() {
    super.initState();
    _wsService = WebSocketService(url: widget.wsUrl)..connect();
  }

  @override
  void dispose() {
    _wsService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('Health Telemetry Monitor'),
        actions: [
          StreamBuilder<WsStatus>(
            stream: _wsService.statusStream,
            initialData: WsStatus.connecting,
            builder: (context, snapshot) {
              final status = snapshot.data ?? WsStatus.disconnected;
              final Color dotColor;
              final String label;

              switch (status) {
                case WsStatus.connected:
                  dotColor = const Color(0xFF2E7D32);
                  label = 'LIVE';
                case WsStatus.connecting:
                  dotColor = const Color(0xFFF57C00);
                  label = 'SYNC';
                case WsStatus.disconnected:
                  dotColor = const Color(0xFFC62828);
                  label = 'RETRY';
              }

              return Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: dotColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      label,
                      style: TextStyle(
                        color: dotColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: StreamBuilder<HealthTelemetry>(
          stream: _wsService.telemetryStream,
          initialData: HealthTelemetry.empty(),
          builder: (context, snapshot) {
            final telemetry = snapshot.data ?? HealthTelemetry.empty();

            return Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: SensorMetricCard(
                        title: 'HEART RATE',
                        value: '${telemetry.bpm}',
                        unit: 'BPM',
                        icon: Icons.favorite,
                        accentColor: const Color(0xFFD32F2F),
                        isWarning: telemetry.bpm > 120 ||
                            (telemetry.bpm > 0 && telemetry.bpm < 50),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SensorMetricCard(
                        title: 'OXYGEN (SpO2)',
                        value: '${telemetry.spo2}',
                        unit: '%',
                        icon: Icons.air,
                        accentColor: const Color(0xFF1976D2),
                        isWarning: telemetry.spo2 > 0 && telemetry.spo2 < 94,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SensorMetricCard(
                  title: 'ECG RAW SIGNAL',
                  value:
                      telemetry.leadsOff ? 'LEADS OFF' : '${telemetry.ecgRaw}',
                  unit: telemetry.leadsOff ? '!' : 'mV',
                  icon: Icons.monitor_heart,
                  accentColor: const Color(0xFF388E3C),
                  isWarning: telemetry.leadsOff,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}