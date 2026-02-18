class ApiEndpoints {
  ApiEndpoints._();

  static const String prediction = '/prediction';
  static const String health = '/health';
  static const String triggerPrediction = '/trigger-prediction';

  static String predictionHistory(String symbol) =>
      '/prediction/history/$symbol';
  static String predictionStats(String symbol) =>
      '/prediction/history/$symbol/stats';
  static String updatePrediction(int id) => '/prediction/update/$id';
}
