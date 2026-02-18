class AppConstants {
  AppConstants._();

  // API Configuration
  static const String baseUrl = 'http://192.168.18.100:5000';
  static const String apiPrefix = '/api';

  // Timeouts
  static const Duration connectionTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 10);

  // Default Values
  static const String defaultSymbol = 'BRIS.JK';
  static const String companyName = 'PT Bank Syariah Indonesia Tbk.';

  // Chart Configuration
  static const int defaultHistoryLimit = 30;
  static const int chartHistoryLimit = 100;
  static const double candleWidth = 25.0;
  static const double chartMarginPercent = 0.15;

  // UI Configuration
  static const double bottomSheetHeight = 0.85;
}
