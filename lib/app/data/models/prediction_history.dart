class PredictionHistoryModel {
  final int id;
  final String symbol;
  final String predictionDate;
  final double predictedPrice;
  final double currentPrice;
  final String direction;
  final double changePercent;
  final double? actualPrice;
  final bool? isCorrect;
  final String createdAt;
  final String? updatedAt;

  PredictionHistoryModel({
    required this.id,
    required this.symbol,
    required this.predictionDate,
    required this.predictedPrice,
    required this.currentPrice,
    required this.direction,
    required this.changePercent,
    this.actualPrice,
    this.isCorrect,
    required this.createdAt,
    this.updatedAt,
  });

  factory PredictionHistoryModel.fromJson(Map<String, dynamic> json) {
    return PredictionHistoryModel(
      id: json['id'] ?? 0,
      symbol: json['symbol'] ?? '',
      predictionDate: json['prediction_date'] ?? '',
      predictedPrice: (json['predicted_price'] ?? 0).toDouble(),
      currentPrice: (json['current_price'] ?? 0).toDouble(),
      direction: json['direction'] ?? '',
      changePercent: (json['change_percent'] ?? 0).toDouble(),
      actualPrice: json['actual_price'] != null
          ? (json['actual_price'] as num).toDouble()
          : null,
      isCorrect: json['is_correct'],
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'symbol': symbol,
      'prediction_date': predictionDate,
      'predicted_price': predictedPrice,
      'current_price': currentPrice,
      'direction': direction,
      'change_percent': changePercent,
      'actual_price': actualPrice,
      'is_correct': isCorrect,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  // Helper getters
  bool get isPending => actualPrice == null;

  String get status {
    if (isPending) return 'Pending';
    return isCorrect == true ? 'Correct' : 'Wrong';
  }

  String get statusIcon {
    if (isPending) return '🔮';
    return isCorrect == true ? '✓' : '✗';
  }
}

class PredictionStatsModel {
  final int totalPredictions;
  final int correct;
  final int wrong;
  final double accuracyPercent;
  final double avgError;

  PredictionStatsModel({
    required this.totalPredictions,
    required this.correct,
    required this.wrong,
    required this.accuracyPercent,
    required this.avgError,
  });

  factory PredictionStatsModel.fromJson(Map<String, dynamic> json) {
    return PredictionStatsModel(
      totalPredictions: json['total_predictions'] ?? 0,
      correct: json['correct'] ?? 0,
      wrong: json['wrong'] ?? 0,
      accuracyPercent: (json['accuracy_percent'] ?? 0).toDouble(),
      avgError: (json['avg_error'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total_predictions': totalPredictions,
      'correct': correct,
      'wrong': wrong,
      'accuracy_percent': accuracyPercent,
      'avg_error': avgError,
    };
  }
}
