import 'package:indrnn_mobile/app/data/models/stock.dart';

class PredictionModel {
  final String status;
  final String symbol;
  final double currentPrice;
  final double predictedPrice;
  final String direction;
  final double changePercent;
  final String predictionForDate;
  final String lastUpdated;
  final List<OHLCData> ohlcData;

  PredictionModel({
    required this.status,
    required this.symbol,
    required this.currentPrice,
    required this.predictedPrice,
    required this.direction,
    required this.changePercent,
    required this.predictionForDate,
    required this.lastUpdated,
    required this.ohlcData,
  });

  factory PredictionModel.fromJson(Map<String, dynamic> json) {
    return PredictionModel(
      status: json['status'] ?? '',
      symbol: json['symbol'] ?? '',
      currentPrice: (json['current_price'] ?? 0).toDouble(),
      predictedPrice: (json['predicted_price'] ?? 0).toDouble(),
      direction: json['direction'] ?? '',
      changePercent: (json['change_percent'] ?? 0).toDouble(),
      predictionForDate: json['prediction_for_date'] ?? '',
      lastUpdated: json['last_updated'] ?? '',
      ohlcData:
          (json['ohlc_data'] as List<dynamic>?)
              ?.map((e) => OHLCData.fromJson(e))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'symbol': symbol,
      'current_price': currentPrice,
      'predicted_price': predictedPrice,
      'direction': direction,
      'change_percent': changePercent,
      'prediction_for_date': predictionForDate,
      'last_updated': lastUpdated,
      'ohlc_data': ohlcData,
    };
  }
}
