import 'package:get/get.dart';
import 'package:indrnn_mobile/app/data/models/prediction_history.dart';
import 'package:indrnn_mobile/app/data/services/prediction_history_service.dart';
import 'package:indrnn_mobile/app/core/constants/app_constants.dart';
import 'package:indrnn_mobile/app/shared/utils.dart';

/// Controller for managing prediction history state and operations
class PredictionHistoryController extends GetxController {
  // Service
  final PredictionHistoryService _service;

  // Observable state
  final RxList<PredictionHistoryModel> history = <PredictionHistoryModel>[].obs;
  final Rx<PredictionStatsModel?> stats = Rx<PredictionStatsModel?>(null);
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  PredictionHistoryController({PredictionHistoryService? service})
    : _service = service ?? PredictionHistoryService();

  @override
  void onInit() {
    super.onInit();
    loadHistoryAndStats(AppConstants.defaultSymbol);
  }

  /// Load history for a symbol
  Future<void> loadHistory(
    String symbol, {
    int limit = AppConstants.defaultHistoryLimit,
  }) async {
    await _executeWithLoading(() async {
      final result = await _service.getHistory(symbol: symbol, limit: limit);
      history.value = result;
    });
  }

  /// Load statistics for a symbol
  Future<void> loadStats(String symbol) async {
    try {
      final result = await _service.getStats(symbol);
      stats.value = result;
    } catch (e) {
      _showErrorMessage('Failed to load stats', e.toString());
    }
  }

  /// Load both history and stats
  Future<void> loadHistoryAndStats(String symbol) async {
    await Future.wait([loadHistory(symbol), loadStats(symbol)]);
  }

  /// Refresh history and stats
  Future<void> refreshHistoryAndStats(String symbol) async {
    await loadHistoryAndStats(symbol);
  }

  /// Update actual price for a prediction
  Future<void> updateActualPrice(int predictionId, double actualPrice) async {
    try {
      final success = await _service.updateActualPrice(
        predictionId: predictionId,
        actualPrice: actualPrice,
      );

      if (success) {
        _showSuccessMessage('Prediction updated successfully');
        await loadHistory(AppConstants.defaultSymbol);
      } else {
        throw Exception('Update failed');
      }
    } catch (e) {
      _showErrorMessage('Failed to update', e.toString());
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
      _showErrorMessage('Error', message);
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

  // Computed properties
  List<PredictionHistoryModel> get pendingPredictions =>
      history.where((p) => p.isPending).toList();

  List<PredictionHistoryModel> get completedPredictions =>
      history.where((p) => !p.isPending).toList();

  int get correctCount => history.where((p) => p.isCorrect == true).length;

  int get wrongCount => history.where((p) => p.isCorrect == false).length;

  bool get hasData => history.isNotEmpty;
  bool get hasStats => stats.value != null;
  bool get hasError => errorMessage.value.isNotEmpty;

  // Formatting methods (delegated to FormatUtils)
  String formatPrice(double price) => FormatUtils.formatIDR(price);
  String formatPercent(double percent) => FormatUtils.formatPercent(percent);
}
