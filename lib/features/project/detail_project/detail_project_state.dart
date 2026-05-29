import 'package:get/get.dart';

import '../../../data/models/prediction_model.dart';
import '../../../data/models/project_model.dart';
import '../../../data/models/task_model.dart';

class DetailProjectState {
  final project = Rxn<ProjectModel>();
  final tasks = <TaskModel>[].obs;
  final prediction = Rxn<PredictionModel>();
  final isLoading = true.obs;
  final showFullDescription = false.obs;
}
