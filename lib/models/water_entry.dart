class WaterEntry {
  final String id;
  final int amountMl;
  final DateTime timestamp;
  final String label;

  const WaterEntry({
    required this.id,
    required this.amountMl,
    required this.timestamp,
    this.label = 'كوب ماء',
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amountMl': amountMl,
      'timestamp': timestamp.toIso8601String(),
      'label': label,
    };
  }

  factory WaterEntry.fromJson(Map<String, dynamic> json) {
    return WaterEntry(
      id: json['id'] as String,
      amountMl: (json['amountMl'] as num).toInt(),
      timestamp: DateTime.parse(json['timestamp'] as String),
      label: (json['label'] as String?) ?? 'كوب ماء',
    );
  }
}
