import 'package:get/get.dart';
import 'package:indrnn_mobile/app/modules/prediction/controllers/prediction_history_controller.dart';

import '../controllers/prediction_controller.dart';

class PredictionBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PredictionController>(() => PredictionController());
    Get.lazyPut<PredictionHistoryController>(
      () => PredictionHistoryController(),
    );
  }
}
