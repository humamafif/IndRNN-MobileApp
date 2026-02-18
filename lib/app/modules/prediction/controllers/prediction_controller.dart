import 'package:get/get.dart';
import 'package:indrnn_mobile/app/data/models/prediction.dart';
import 'package:indrnn_mobile/app/data/models/prediction_history.dart';
import 'package:indrnn_mobile/app/data/services/prediction_history_service.dart';
import 'package:indrnn_mobile/app/data/services/prediction_service.dart';
import 'package:indrnn_mobile/app/core/constants/app_constants.dart';
import 'package:indrnn_mobile/app/shared/utils.dart';

/// Controller for managing prediction state and operations
class PredictionController extends GetxController {
  // Services
  final PredictionService _predictionService;
  final PredictionHistoryService _historyService;

  // Observable state
  final Rx<PredictionModel?> prediction = Rx<PredictionModel?>(null);
  final RxList<PredictionHistoryModel> historicalPredictions =
      <PredictionHistoryModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  PredictionController({
    PredictionService? predictionService,
    PredictionHistoryService? historyService,
  }) : _predictionService = predictionService ?? PredictionService(),
       _historyService = historyService ?? PredictionHistoryService();

  @override
  void onInit() {
    super.onInit();
    loadData();
  }

  /// Load all required data
  Future<void> loadData() async {
    await _executeWithLoading(() async {
      await Future.wait([_fetchPrediction(), _fetchHistoricalPredictions()]);
    });
  }

  /// Refresh all data
  Future<void> refreshData() async {
    await loadData();
  }

  /// Trigger manual prediction
  Future<void> triggerManualPrediction() async {
    await _executeWithLoading(() async {
      await _predictionService.triggerPrediction();

      _showSuccessMessage('Prediction triggered successfully');
      await loadData();
    });
  }

  /// Fetch current prediction from API
  Future<void> _fetchPrediction() async {
    try {
      final result = await _predictionService.getPrediction();
      prediction.value = result;
    } catch (e) {
      _logError('fetching prediction', e);
      rethrow;
    }
  }

  /// Fetch historical predictions for chart
  Future<void> _fetchHistoricalPredictions() async {
    try {
      final result = await _historyService.getHistory(
        symbol: AppConstants.defaultSymbol,
        limit: AppConstants.chartHistoryLimit,
      );

      // Reverse to show oldest first for chart alignment
      historicalPredictions.value = result.reversed.toList();

      _logInfo('Fetched ${result.length} historical predictions');
    } catch (e) {
      _logError('fetching historical predictions', e);
      // Don't rethrow - historical predictions are optional
      historicalPredictions.clear();
    }
  }

  /// Execute operation with loading state management
  Future<void> _executeWithLoading(Future<void> Function() operation) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      await operation();
    } catch (e) {
      final message = e.toString();
      errorMessage.value = message;
      _showErrorMessage('Failed to complete operation', message);
    } finally {
      isLoading.value = false;
    }
  }

  /// Show success message to user
  void _showSuccessMessage(String message) {
    Get.snackbar('Success', message, snackPosition: SnackPosition.BOTTOM);
  }

  /// Show error message to user
  void _showErrorMessage(String title, String message) {
    Get.snackbar(title, message, snackPosition: SnackPosition.BOTTOM);
  }

  /// Log error for debugging
  void _logError(String operation, dynamic error) {
    print('Error while $operation: $error');
  }

  /// Log info for debugging
  void _logInfo(String message) {
    print('✓ $message');
  }

  // Computed properties
  bool get hasData => prediction.value != null;
  bool get hasError => errorMessage.value.isNotEmpty;
  bool get hasHistoricalData => historicalPredictions.isNotEmpty;

  // Formatting methods (delegated to FormatUtils)
  String formatIDR(double price) => FormatUtils.formatIDR(price);
  String formatPercent(double percent) => FormatUtils.formatPercent(percent);
}
