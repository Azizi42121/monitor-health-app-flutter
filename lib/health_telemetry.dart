class HealthTelemetry {
  final int bpm;
  final int spo2;
  final int ecgRaw;
  final bool leadsOff;

  const HealthTelemetry({
    required this.bpm,
    required this.spo2,
    required this.ecgRaw,
    required this.leadsOff,
  });

  factory HealthTelemetry.fromJson(Map<String, dynamic> json) {
    return HealthTelemetry(
      bpm: (json['bpm'] as num?)?.toInt() ?? 0,
      spo2: (json['spo2'] as num?)?.toInt() ?? 0,
      ecgRaw: (json['ecg_raw'] as num?)?.toInt() ?? 0,
      leadsOff: json['leads_off'] as bool? ?? false,
    );
  }

  factory HealthTelemetry.empty() {
    return const HealthTelemetry(bpm: 0, spo2: 0, ecgRaw: 0, leadsOff: false);
  }
}