class OHLCData {
  final String date;
  final double open;
  final double high;
  final double low;
  final double close;

  OHLCData({
    required this.date,
    required this.open,
    required this.high,
    required this.low,
    required this.close,
  });

  factory OHLCData.fromJson(Map<String, dynamic> json) {
    return OHLCData(
      date: json['date'] ?? '',
      open: (json['open'] ?? 0).toDouble(),
      high: (json['high'] ?? 0).toDouble(),
      low: (json['low'] ?? 0).toDouble(),
      close: (json['close'] ?? 0).toDouble(),
    );
  }
}
