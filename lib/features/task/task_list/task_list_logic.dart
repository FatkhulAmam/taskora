import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:taskora/features/task/task_list/task_list_state.dart';
import '../../../data/models/project_model.dart';
import '../../../data/models/task_model.dart';
import '../../../routes/app_routes.dart';

class TaskListLogic extends GetxController {
  final TaskListState state = TaskListState();
  final _db = FirebaseFirestore.instance;
  final _uid = FirebaseAuth.instance.currentUser!.uid;

  @override
  void onInit() {
    super.onInit();

    final args = Get.arguments;
    if (args != null && args['projectId'] != null) {
      _fetchProjectsAndSelect(args['projectId']);
    } else {
      _fetchProjects();
    }
  }

  // ─── Fetch projects ──────────────────────────────────
  Future<void> _fetchProjects() async {
    state.isLoading.value = true;
    final snap = await _db
        .collection('projects')
        .where('is_deleted', isEqualTo: false)
        .get();

    state.projects.value = snap.docs
        .map((doc) => ProjectModel.fromFirestore(doc))
        .where((p) => p.members.any((m) => m['uid'] == _uid))
        .toList();

    if (state.projects.isNotEmpty) {
      _listenTasks(state.projects[0].id);
    }
    state.isLoading.value = false;
  }

  Future<void> _fetchProjectsAndSelect(String projectId) async {
    state.isLoading.value = true;
    final snap = await _db
        .collection('projects')
        .where('is_deleted', isEqualTo: false)
        .get();

    state.projects.value = snap.docs
        .map((doc) => ProjectModel.fromFirestore(doc))
        .where((p) => p.members.any((m) => m['uid'] == _uid))
        .toList();

    // Set index ke project yang dipilih
    final index = state.projects.indexWhere((p) => p.id == projectId);
    if (index >= 0) {
      state.selectedProjectIndex.value = index;
      _listenTasks(projectId);
    } else if (state.projects.isNotEmpty) {
      _listenTasks(state.projects[0].id);
    }
    state.isLoading.value = false;
  }

  // ─── Listen tasks realtime ───────────────────────────
  void _listenTasks(String projectId) {
    _db
        .collection('projects')
        .doc(projectId)
        .collection('tasks')
        .where('is_deleted', isEqualTo: false)
        .snapshots()
        .listen((snap) {
      state.tasks.value = snap.docs
          .map((doc) => TaskModel.fromFirestore(doc))
          .toList();
    });
  }

  // ─── Getters ─────────────────────────────────────────
  List<TaskModel> get filteredTasks {
    switch (state.selectedFilter.value) {
      case 1: return state.tasks.where((t) => t.status == 'todo').toList();
      case 2: return state.tasks.where((t) => t.status == 'in_progress').toList();
      case 3: return state.tasks.where((t) => t.status == 'done').toList();
      default: return state.tasks;
    }
  }

  int get totalCount => state.tasks.length;
  int get todoCount => state.tasks.where((t) => t.status == 'todo').length;
  int get inProgressCount => state.tasks.where((t) => t.status == 'in_progress').length;
  int get doneCount => state.tasks.where((t) => t.status == 'done').length;

  ProjectModel? get currentProject =>
      state.projects.isNotEmpty ? state.projects[state.selectedProjectIndex.value] : null;

  String get currentProjectId =>
      state.projects.isNotEmpty ? state.projects[state.selectedProjectIndex.value].id : '';

  // ─── Methods ─────────────────────────────────────────
  void toggleDropdown() => state.isDropdownOpen.toggle();

  void selectProject(int index) {
    state.selectedProjectIndex.value = index;
    state.isDropdownOpen.value = false;
    state.selectedFilter.value = 0;
    _listenTasks(state.projects[index].id);
  }

  void selectFilter(int index) => state.selectedFilter.value = index;

  void goToDetail(TaskModel task) {
    Get.toNamed(Routes.TASK_DETAIL, arguments: {
      'projectId': currentProjectId,
      'taskId'   : task.id,
    });
  }

  void goToCreate() {
    Get.toNamed(Routes.CE_TASK, arguments: {
      'isEdit'   : false,
      'projectId': currentProjectId,
    });
  }
}