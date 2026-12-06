import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/status.dart' as status;

class HealthMonitorWidget extends StatefulWidget {
  final String wsUrl;

  const HealthMonitorWidget ({
    super.key,
    this.wsUrl = 'ws://127.0.0:8000/ws/health-monitor'
  });

  @override
  State<HealthMonitorWidget> createState() => _HealthMonitorWidgetState();
}

class _HealthMonitorWidgetState extends State<HealthMonitorWidget> {
  late final WebSocketChannel _channel;

  @override
  void initState() {
    super.initState();
    // Buka koneksi sekali saat widget pertama kali diinisialisasi
    _channel = WebSocketChannel.connect(Uri.parse(widget.wsUrl));
  }

  @override
  void dispose() {
    // Tutup koneksi saat widget dihancurkan
    _channel.sink.close(status.goingAway);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: _channel.stream,
      builder: (context, snapshot) {
        // Kondisi 1: Menunggu koneksi atau data pertama masuk
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 12),
                Text('Menghubungkan ke server...'),
              ],
            ),
          );
        }

        // Kondisi 2: Terjadi error jaringan atau koneksi ditolak
        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Koneksi gagal: ${snapshot.error}',
              style: const TextStyle(color: Color(0xFFD32F2F)),
            ),
          );
        }

        // Kondisi 3: Koneksi ditutup oleh server
        if (snapshot.connectionState == ConnectionState.done) {
          return const Center(
            child: Text('Koneksi terputus dari server.'),
          );
        }

        // Kondisi 4: Data JSON berhasil diterima
        if (snapshot.hasData) {
          try {
            final rawMessage = snapshot.data as String;
            final Map<String, dynamic> payload = jsonDecode(rawMessage);

            final bpm = payload['bpm'] ?? '--';
            final spo2 = payload['spo2'] ?? '--';

            return Card(
              margin: const EdgeInsets.all(16),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$bpm BPM',
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                    const SizedBox(height: 8),
                    Text('SpO2: $spo2%'),
                  ],
                ),
              ),
            );
          } catch (e) {
            return Center(
              child: Text('Format data tidak valid: ${snapshot.data}'),
            );
          }
        }

        return const SizedBox.shrink();
      },
    );
  }
}
