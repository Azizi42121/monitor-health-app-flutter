import 'dart:async';
import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'health_telemetry.dart';

enum WsStatus { connecting, connected, disconnected }

class WebSocketService {
  final String url;
  final Duration reconnectDelay;

  WebSocketChannel? _channel;
  Timer? _reconnectTimer;
  bool _isDisposed = false;

  final _telemetryController = StreamController<HealthTelemetry>.broadcast();
  final _statusController = StreamController<WsStatus>.broadcast();

  Stream<HealthTelemetry> get telemetryStream => _telemetryController.stream;
  Stream<WsStatus> get statusStream => _statusController.stream;

  WebSocketService({
    required this.url,
    this.reconnectDelay = const Duration(seconds: 3),
  });

  void connect() {
    if (_isDisposed) return;

    _reconnectTimer?.cancel();
    _statusController.add(WsStatus.connecting);

    try {
      _channel = WebSocketChannel.connect(Uri.parse(url));
      _statusController.add(WsStatus.connected);

      _channel!.stream.listen(
        (rawMessage) {
          try {
            final decoded =
                jsonDecode(rawMessage as String) as Map<String, dynamic>;
            final telemetry = HealthTelemetry.fromJson(decoded);
            if (!_telemetryController.isClosed) {
              _telemetryController.add(telemetry);
            }
          } catch (_) {
            // Abaikan paket JSON yang rusak agar stream tidak berhenti
          }
        },
        onError: (_) => _scheduleReconnect(),
        onDone: () => _scheduleReconnect(),
        cancelOnError: true,
      );
    } catch (_) {
      _scheduleReconnect();
    }
  }

  void _scheduleReconnect() {
    if (_isDisposed) return;

    _channel?.sink.close();
    _channel = null;

    if (!_statusController.isClosed) {
      _statusController.add(WsStatus.disconnected);
    }

    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(reconnectDelay, connect);
  }

  void dispose() {
    _isDisposed = true;
    _reconnectTimer?.cancel();
    _channel?.sink.close();
    _telemetryController.close();
    _statusController.close();
  }
}