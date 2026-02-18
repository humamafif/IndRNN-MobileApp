import 'package:dio/dio.dart';
import 'package:indrnn_mobile/app/core/constants/api_endpoints.dart';
import 'package:indrnn_mobile/app/core/constants/app_constants.dart';
import 'package:indrnn_mobile/app/data/models/prediction.dart';

/// Service for handling prediction API calls
class PredictionService {
  final Dio _dio;

  PredictionService({Dio? dio})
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

  /// Get current prediction
  Future<PredictionModel> getPrediction() async {
    try {
      final response = await _dio.get(ApiEndpoints.prediction);

      if (response.statusCode == 200) {
        return PredictionModel.fromJson(response.data);
      } else {
        throw _createException(
          'Failed to load prediction',
          response.statusCode,
        );
      }
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  /// Check API health status
  Future<Map<String, dynamic>> getHealth() async {
    try {
      final response = await _dio.get(ApiEndpoints.health);
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw Exception('Health check failed: $e');
    }
  }

  /// Trigger manual prediction
  Future<PredictionModel> triggerPrediction() async {
    try {
      final response = await _dio.post(ApiEndpoints.triggerPrediction);

      if (response.statusCode == 200 && response.data['status'] == 'success') {
        return PredictionModel.fromJson(response.data['data']);
      } else {
        throw _createException(
          'Failed to trigger prediction',
          response.statusCode,
        );
      }
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw Exception('Trigger prediction failed: $e');
    }
  }

  /// Handle DioException and return appropriate error message
  Exception _handleDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return Exception('Connection timeout. Please check your internet.');
      case DioExceptionType.receiveTimeout:
        return Exception('Server timeout. Please try again.');
      case DioExceptionType.badResponse:
        if (e.response?.statusCode == 404) {
          return Exception(
            'No prediction available yet. Please try again later.',
          );
        }
        return Exception('Server error: ${e.response?.statusCode}');
      case DioExceptionType.connectionError:
        return Exception('No internet connection. Please check your network.');
      default:
        return Exception('Network error: ${e.message}');
    }
  }

  /// Create a formatted exception with status code
  Exception _createException(String message, int? statusCode) {
    return Exception('$message${statusCode != null ? ': $statusCode' : ''}');
  }
}
