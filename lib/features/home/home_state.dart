import 'package:get/get.dart';

import '../../data/models/project_model.dart';
import '../../data/models/user_model.dart';

class HomeState {
  final user = Rxn<UserModel>();
  final projects = <ProjectModel>[].obs;
  final isLoading = false.obs;

  int get activeProjects => projects.where((p) => p.status == 'active').length;
}
