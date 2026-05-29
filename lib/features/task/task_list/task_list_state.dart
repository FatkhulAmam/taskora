import 'package:get/get.dart';

import '../../../data/models/project_model.dart';
import '../../../data/models/task_model.dart';

class TaskListState {
  final isDropdownOpen = false.obs;
  final selectedProjectIndex = 0.obs;

  final selectedFilter = 0.obs;

  final projects = <ProjectModel>[].obs;
  final tasks = <TaskModel>[].obs;
  final isLoading = false.obs;
}
