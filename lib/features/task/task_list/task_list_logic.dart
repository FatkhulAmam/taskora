import 'package:get/get.dart';
import 'package:taskora/routes/app_routes.dart';

import '../../../data/models/task_model.dart';
import 'task_list_state.dart';

class TaskListLogic extends GetxController {

  // ─── Dropdown ────────────────────────────────────────
  final isDropdownOpen = false.obs;
  final selectedProjectIndex = 0.obs;

  // ─── Filter ──────────────────────────────────────────
  // 0 = Semua | 1 = To Do | 2 = InProgress | 3 = Selesai
  final selectedFilter = 0.obs;

  // ─── Data ────────────────────────────────────────────
  final projects = <ProjectItem>[
    ProjectItem(
      name: 'TASKORA mobile App',
      risk: 'High',
      taskCount: 10,
      sprint: 'Sprint 3',
      colorKey: 'primary',
    ),
    ProjectItem(
      name: 'E-Commerce Sell App',
      risk: 'High',
      taskCount: 10,
      sprint: 'Sprint 3',
      colorKey: 'warning',
    ),
  ];

  final _tasks = <TaskModel>[
    TaskModel(
      id: '1',
      title: 'Integrasi API Profile',
      description: '',
      assigneeName: 'Fathul Amam',
      assigneeInitials: 'FA',
      status: 'inprogress',
      priority: 'tinggi',
      startDate: DateTime(2026, 3, 20),
      deadline: DateTime(2026, 3, 20), assigneeColor: '',
    ),
    TaskModel(
      id: '2',
      title: 'Integrasi API Profile',
      description: '',
      assigneeName: 'Fathul Amam',
      assigneeInitials: 'FA',
      status: 'todo',
      priority: 'sedang',
      startDate: DateTime(2026, 3, 20),
      deadline: DateTime(2026, 3, 20), assigneeColor: '',
    ),
    TaskModel(
      id: '3',
      title: 'Integrasi API Profile',
      description: '',
      assigneeName: 'Fathul Amam',
      assigneeInitials: 'FA',
      status: 'done',
      priority: 'rendah',
      startDate: DateTime(2026, 3, 20),
      deadline: DateTime(2026, 3, 20), assigneeColor: '',
    ),
  ].obs;

  // ─── Getters ─────────────────────────────────────────
  List<TaskModel> get filteredTasks {
    switch (selectedFilter.value) {
      case 1:
        return _tasks.where((t) => t.status == 'todo').toList();
      case 2:
        return _tasks.where((t) => t.status == 'inprogress').toList();
      case 3:
        return _tasks.where((t) => t.status == 'done').toList();
      default:
        return _tasks;
    }
  }

  int get totalCount => _tasks.length;

  int get todoCount => _tasks.where((t) => t.status == 'todo').length;

  int get inProgressCount =>
      _tasks.where((t) => t.status == 'inprogress').length;

  int get doneCount => _tasks.where((t) => t.status == 'done').length;

  ProjectItem get currentProject => projects[selectedProjectIndex.value];

  // ─── Methods ─────────────────────────────────────────
  void toggleDropdown() => isDropdownOpen.toggle();

  void selectProject(int index) {
    selectedProjectIndex.value = index;
    isDropdownOpen.value = false;
  }

  void selectFilter(int index) => selectedFilter.value = index;

  void goToDetail(TaskModel task) {
    Get.toNamed(Routes.TASK_DETAIL);
  }

  void goToCreate() {
    Get.toNamed(Routes.CE_TASK);
  }
}
