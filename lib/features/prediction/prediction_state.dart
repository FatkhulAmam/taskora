import 'package:get/get.dart';

import '../../data/models/prediction_model.dart';

class PredictionState {
  final isLoading     = false.obs;
  final isRefreshing  = false.obs;
  final prediction    = Rxn<PredictionModel>();
  final factors       = <RiskFactor>[].obs;
  final recommendations = <String>[].obs;
}