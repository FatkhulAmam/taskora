import 'dart:async';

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
  final _taskListeners = <String, StreamSubscription>{};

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

      // Listen tasks per project secara realtime
      for (final project in allProjects) {
        _listenProjectTasks(project);
      }

      state.isLoading.value = false;
    });
  }

  final _enrichedProjects = <String, ProjectModel>{};

  void _listenProjectTasks(ProjectModel project) {
    if (_taskListeners.containsKey(project.id)) return;

    final subscription = _db
        .collection('projects')
        .doc(project.id)
        .collection('tasks')
        .where('is_deleted', isEqualTo: false)
        .snapshots()
        .listen((taskSnap) async {
      final tasks = taskSnap.docs;
      final total = tasks.length;
      final done = tasks.where((t) => t['status'] == 'done').length;
      final progress = total == 0 ? 0.0 : done / total;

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
        if (delayRisk == 0) riskLevel = 'Rendah';
        else if (delayRisk == 1) riskLevel = 'Sedang';
        else if (delayRisk == 2) riskLevel = 'Tinggi';
      }

      _enrichedProjects[project.id] = ProjectModel(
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

      state.projects.value = _enrichedProjects.values.toList();
    });

    _taskListeners[project.id] = subscription;
  }

  @override
  void onClose() {
    for (final sub in _taskListeners.values) {
      sub.cancel();
    }
    _taskListeners.clear();
    super.onClose();
  }
}
