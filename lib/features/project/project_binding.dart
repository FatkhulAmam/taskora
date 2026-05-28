import 'package:get/get.dart';
import 'package:taskora/features/project/create_edit_project/create_edit_project_logic.dart';
import 'package:taskora/features/project/detail_project/detail_project_logic.dart';

class ProjectBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CreateEditProjectLogic>(() => CreateEditProjectLogic());
    Get.lazyPut<DetailProjectLogic>(() => DetailProjectLogic());
  }
}