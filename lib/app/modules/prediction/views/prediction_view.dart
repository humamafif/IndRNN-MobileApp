import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:indrnn_mobile/app/modules/prediction/controllers/prediction_history_controller.dart';
import 'package:indrnn_mobile/app/modules/prediction/views/widgets/prediction_history_widget.dart';
import 'package:indrnn_mobile/app/modules/prediction/views/widgets/price_chart_widget.dart';
import '../controllers/prediction_controller.dart';

class PredictionView extends StatelessWidget {
  const PredictionView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(PredictionController());

    return Scaffold(
      backgroundColor: Colors.white,
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Loading prediction...'),
              ],
            ),
          );
        }

        if (controller.errorMessage.value.isNotEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    'Error',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    controller.errorMessage.value,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: controller.triggerManualPrediction,
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Trigger Prediction'),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: controller.refreshData,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        final prediction = controller.prediction.value;
        if (prediction == null) {
          return const Center(child: Text('No data available'));
        }

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 42, 16, 0),
              child: _buildStockCard(context, controller, prediction),
            ),

            const Divider(height: 1, thickness: 1),

            Expanded(
              child: RefreshIndicator(
                onRefresh: () async => controller.refreshData(),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
                  child: _buildHistoricalCard(context, controller, prediction),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildStockCard(
    BuildContext context,
    PredictionController controller,
    prediction,
  ) {
    final ohlc = prediction.ohlcData;
    var percentage = 0.0;
    if (ohlc != null && ohlc.length > 1) {
      final yesterday = ohlc[ohlc.length - 2];
      percentage = prediction.currentPrice - yesterday.close;
    } else {
      percentage = 0.0;
    }
    return Column(
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: Colors.grey[100],
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Image.asset("assets/BSI LOGO.png"),
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  prediction.symbol,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text(
                  "PT Bank Syariah Indonesia Tbk.",
                  style: TextStyle(color: Colors.grey, fontSize: 10),
                ),
              ],
            ),
            const Spacer(),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  controller.formatIDR(prediction.currentPrice),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.blueAccent,
                  ),
                ),
                Row(
                  children: [
                    Icon(
                      percentage >= 0
                          ? Icons.arrow_upward
                          : Icons.arrow_downward,
                      color: percentage >= 0 ? Colors.green : Colors.red,
                      size: 14,
                    ),
                    Text(
                      percentage.toStringAsFixed(2),
                      style: TextStyle(
                        color: percentage >= 0 ? Colors.green : Colors.red,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        const Divider(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: statColumn('Low', controller.formatIDR(ohlc.last.low)),
            ),
            Expanded(
              child: statColumn('High', controller.formatIDR(ohlc.last.high)),
            ),
            Expanded(
              child: statColumn('Open', controller.formatIDR(ohlc.last.open)),
            ),
          ],
        ),

        const SizedBox(height: 12),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Prediction (tomorrow)',
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 4),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  children: [
                    Icon(
                      prediction.direction == 'UP'
                          ? Icons.arrow_upward
                          : Icons.arrow_downward,
                      color: prediction.direction == 'UP'
                          ? Colors.green
                          : Colors.red,
                      size: 20,
                    ),
                    Text(
                      controller.formatIDR(prediction.predictedPrice),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: prediction.direction == 'UP'
                            ? Colors.green
                            : Colors.red,
                      ),
                    ),
                  ],
                ),
                Text(
                  controller.formatPercent(prediction.changePercent),
                  style: TextStyle(
                    fontSize: 14,
                    color: prediction.direction == 'UP'
                        ? Colors.green
                        : Colors.red,
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget statColumn(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        children: [
          Text(label),
          Text(
            value,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            textAlign: TextAlign.right,
          ),
        ],
      ),
    );
  }

  Widget _buildHistoricalCard(
    BuildContext context,
    PredictionController controller,
    prediction,
  ) {
    final ohlcData = prediction.ohlcData;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Legend dengan History button
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            children: [
              // Actual legend
              Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  color: Colors.green,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 6),
              const Text(
                'Actual',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(width: 16),
              // Prediction legend
              Container(
                width: 20,
                height: 2,
                decoration: BoxDecoration(
                  color: Colors.blue,
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                'Prediction',
                style: const TextStyle(fontSize: 12, color: Colors.blue),
                overflow: TextOverflow.ellipsis,
              ),
              Spacer(),

              // BUTTON HISTORY
              IconButton(
                icon: const Icon(Icons.history, size: 20, color: Colors.blue),
                onPressed: () => showPredictionHistory(context),
                tooltip: 'View History',
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        // Pass historical predictions to chart
        Obx(
          () => PriceCandlestickChart(
            ohlcData: ohlcData,
            historicalPredictions: controller.historicalPredictions.isNotEmpty
                ? controller.historicalPredictions
                : null,
          ),
        ),
      ],
    );
  }

  /// Bottom sheet untuk show history
  void showPredictionHistory(BuildContext context) {
    Get.put(PredictionHistoryController());

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            // Handle bar
            Container(
              margin: const EdgeInsets.only(top: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // Header
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Text(
                    'Prediction History',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            // Content
            const Expanded(child: PredictionHistoryWidget()),
          ],
        ),
      ),
    );
  }
}
