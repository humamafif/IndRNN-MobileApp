import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:indrnn_mobile/app/modules/prediction/controllers/prediction_history_controller.dart';

class PredictionHistoryWidget extends GetWidget<PredictionHistoryController> {
  const PredictionHistoryWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.errorMessage.value.isNotEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              Text(controller.errorMessage.value),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => controller.loadHistory('BRIS.JK'),
                child: const Text('Retry'),
              ),
            ],
          ),
        );
      }

      if (controller.history.isEmpty) {
        return const Center(child: Text('No prediction history yet'));
      }

      return Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: controller.history.length,
              itemBuilder: (context, index) {
                final prediction = controller.history[index];
                return _buildHistoryCard(context, prediction);
              },
            ),
          ),
        ],
      );
    });
  }

  Widget _buildHistoryCard(BuildContext context, prediction) {
    final isPending = prediction.isPending;
    final isCorrect = prediction.isCorrect ?? false;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: isPending
                ? Colors.blue.withOpacity(0.1)
                : isCorrect
                ? Colors.green.withOpacity(0.1)
                : Colors.red.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              prediction.statusIcon,
              style: const TextStyle(fontSize: 20),
            ),
          ),
        ),
        title: Row(
          children: [
            Text(
              controller.formatPrice(prediction.predictedPrice),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(width: 8),
            Icon(
              prediction.direction == 'UP'
                  ? Icons.arrow_upward
                  : Icons.arrow_downward,
              color: prediction.direction == 'UP' ? Colors.green : Colors.red,
              size: 16,
            ),
            Text(
              controller.formatPercent(prediction.changePercent),
              style: TextStyle(
                color: prediction.direction == 'UP' ? Colors.green : Colors.red,
                fontSize: 12,
              ),
            ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('For: ${prediction.predictionDate}'),
            if (!isPending)
              Text(
                'Actual: ${controller.formatPrice(prediction.actualPrice!)}',
                style: const TextStyle(fontSize: 12),
              ),
          ],
        ),
        trailing: Chip(
          label: Text(prediction.status, style: const TextStyle(fontSize: 10)),
          backgroundColor: isPending
              ? Colors.blue
              : isCorrect
              ? Colors.green
              : Colors.red,
          labelStyle: const TextStyle(color: Colors.white),
        ),
      ),
    );
  }

  void showPredictionHistory(BuildContext context) {
    if (!Get.isRegistered<PredictionHistoryController>()) {
      Get.put(PredictionHistoryController());
    }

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
            Container(
              margin: const EdgeInsets.only(top: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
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
            const Expanded(child: PredictionHistoryWidget()),
          ],
        ),
      ),
    );
  }
}
