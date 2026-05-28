import 'package:get/get.dart';
import 'package:taskora/features/prediction/prediction_logic.dart';

class PredictionBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PredictionLogic>(() => PredictionLogic());
  }
}