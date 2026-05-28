import 'package:get/get.dart';
import 'package:taskora/features/task/create_edit_task/create_edit_task_logic.dart';
import 'package:taskora/features/task/task_detail/task_detail_logic.dart';
import 'package:taskora/features/task/task_list/task_list_logic.dart';

class TaskBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CreateEditTaskLogic>(() => CreateEditTaskLogic());
    Get.lazyPut<TaskDetailLogic>(() => TaskDetailLogic());
    Get.lazyPut<TaskListLogic>(() => TaskListLogic());
  }
}
