import 'package:dio/dio.dart';
import 'package:indrnn_mobile/app/core/constants/api_endpoints.dart';
import 'package:indrnn_mobile/app/data/models/prediction_history.dart';
import 'package:indrnn_mobile/app/core/constants/app_constants.dart';

class PredictionHistoryService {
  final Dio _dio;

  PredictionHistoryService({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: '${AppConstants.baseUrl}${AppConstants.apiPrefix}',
              connectTimeout: AppConstants.connectionTimeout,
              receiveTimeout: AppConstants.receiveTimeout,
              headers: {
                'Content-Type': 'application/json',
                'Accept': 'application/json',
              },
            ),
          );

  /// Get prediction history
  Future<List<PredictionHistoryModel>> getHistory({
    required String symbol,
    int limit = AppConstants.defaultHistoryLimit,
  }) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.predictionHistory(symbol),
        queryParameters: {'limit': limit},
      );

      if (_isSuccessResponse(response)) {
        final List<dynamic> historyJson = response.data['history'] ?? [];
        return historyJson
            .map((json) => PredictionHistoryModel.fromJson(json))
            .toList();
      } else {
        throw Exception('Failed to load history');
      }
    } on DioException catch (e) {
      throw _handleDioException(e, 'loading history');
    } catch (e) {
      throw Exception('Error loading history: $e');
    }
  }

  /// Get accuracy statistics for a symbol
  Future<PredictionStatsModel> getStats(String symbol) async {
    try {
      final response = await _dio.get(ApiEndpoints.predictionStats(symbol));

      if (_isSuccessResponse(response)) {
        return PredictionStatsModel.fromJson(response.data['stats']);
      } else {
        throw Exception('Failed to load stats');
      }
    } on DioException catch (e) {
      throw _handleDioException(e, 'loading stats');
    } catch (e) {
      throw Exception('Error loading stats: $e');
    }
  }

  /// Update prediction with actual price
  Future<bool> updateActualPrice({
    required int predictionId,
    required double actualPrice,
  }) async {
    try {
      final response = await _dio.put(
        ApiEndpoints.updatePrediction(predictionId),
        data: {'actual_price': actualPrice},
      );

      return _isSuccessResponse(response);
    } on DioException catch (e) {
      throw _handleDioException(e, 'updating prediction');
    } catch (e) {
      throw Exception('Error updating prediction: $e');
    }
  }

  /// Check if response is successful
  bool _isSuccessResponse(Response response) {
    return response.statusCode == 200 && response.data['status'] == 'success';
  }

  /// Handle DioException and return appropriate error message
  Exception _handleDioException(DioException e, String operation) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return Exception('Connection timeout while $operation');
      case DioExceptionType.receiveTimeout:
        return Exception('Server timeout while $operation');
      case DioExceptionType.connectionError:
        return Exception('No internet connection');
      default:
        return Exception('Network error while $operation: ${e.message}');
    }
  }
}
