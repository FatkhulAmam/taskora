import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

import '../../data/models/project_model.dart';
import '../../data/models/user_model.dart';
import 'home_state.dart';

class HomeLogic extends GetxController {
  final HomeState state = HomeState();
  final _db = FirebaseFirestore.instance;
  final _uid = FirebaseAuth.instance.currentUser!.uid;

  @override
  void onInit() {
    super.onInit();
    fetchUser();
    listenProjects();
  }

  void fetchUser() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .get();
    state.user.value = UserModel.fromFirestore(doc);
  }

  void listenProjects() {
    state.isLoading.value = true;
    _db
        .collection('projects')
        .where('is_deleted', isEqualTo: false)
        .snapshots()
        .listen((snap) async {
          final allProjects = snap.docs
              .map((doc) => ProjectModel.fromFirestore(doc))
              .where((p) => p.members.any((m) => m['uid'] == _uid))
              .toList();

          // Fetch task count, progress, risk per project
          final enriched = await Future.wait(
            allProjects.map((project) => _enrichProject(project)),
          );

          state.projects.value = enriched;
          state.isLoading.value = false;
        });
  }

  Future<ProjectModel> _enrichProject(ProjectModel project) async {
    // Fetch tasks
    final tasksSnap = await _db
        .collection('projects')
        .doc(project.id)
        .collection('tasks')
        .where('is_deleted', isEqualTo: false)
        .get();

    final tasks = tasksSnap.docs;
    final total = tasks.length;
    final done = tasks.where((t) => t['status'] == 'done').length;
    final progress = total == 0 ? 0.0 : done / total;

    // Fetch latest prediction
    final predSnap = await _db
        .collection('projects')
        .doc(project.id)
        .collection('predictions')
        .orderBy('predicted_at', descending: true)
        .limit(1)
        .get();

    String riskLevel = '-';
    if (predSnap.docs.isNotEmpty) {
      final delayRisk = predSnap.docs.first['delay_risk'] ?? -1;
      if (delayRisk == 0) {
        riskLevel = 'Rendah';
      } else if (delayRisk == 1) {
        riskLevel = 'Sedang';
      } else if (delayRisk == 2) {
        riskLevel = 'Tinggi';
      }
    }

    return ProjectModel(
      id: project.id,
      name: project.name,
      description: project.description,
      sprintName: project.sprintName,
      labelColor: project.labelColor,
      startDate: project.startDate,
      endDate: project.endDate,
      status: project.status,
      pmId: project.pmId,
      members: project.members,
      isDeleted: project.isDeleted,
      createdAt: project.createdAt,
      taskCount: total,
      progress: progress,
      riskLevel: riskLevel,
    );
  }
}
