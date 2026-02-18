import 'package:get/get.dart';

import '../modules/prediction/bindings/prediction_binding.dart';
import '../modules/prediction/views/prediction_view.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  static const INITIAL = Routes.PREDICTION;

  static final routes = [
    GetPage(
      name: _Paths.PREDICTION,
      page: () => const PredictionView(),
      binding: PredictionBinding(),
    ),
  ];
}
