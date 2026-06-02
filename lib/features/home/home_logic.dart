import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

import '../../data/models/prediction_model.dart';
import '../../data/models/project_model.dart';
import '../../data/models/user_model.dart';
import '../../utils/rule_engine.dart';
import 'home_state.dart';

class HomeLogic extends GetxController {
  final HomeState state = HomeState();
  final _db = FirebaseFirestore.instance;
  final _uid = FirebaseAuth.instance.currentUser!.uid;
  final _taskListeners = <String, StreamSubscription>{};
  final _predictionListeners = <String, StreamSubscription>{};
  final _pendingPerProject = <String, int>{};
  final _overduePerProject = <String, int>{};

  String get greeting {
    final hour = DateTime.now().hour;
    if (hour >= 4 && hour < 11) return 'Selamat Pagi!';
    if (hour >= 11 && hour < 15) return 'Selamat Siang!';
    if (hour >= 15 && hour < 18) return 'Selamat Sore!';
    return 'Selamat Malam!';
  }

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

          for (final project in allProjects) {
            _listenProjectTasks(project);
          }

          state.isLoading.value = false;
        });
  }

  final _enrichedProjects = <String, ProjectModel>{};

  void _listenProjectTasks(ProjectModel project) {
    if (_taskListeners.containsKey(project.id)) return;
    _listenProjectPrediction(project);

    final subscription = _db
        .collection('projects')
        .doc(project.id)
        .collection('tasks')
        .where('is_deleted', isEqualTo: false)
        .snapshots()
        .listen((taskSnap) async {
          final tasks = taskSnap.docs;
          final total = tasks.length;
          final now = DateTime.now();

          int done = 0;
          int pending = 0;
          int overdue = 0;

          for (final t in tasks) {
            final status = (t['status'] ?? '') as String;
            final due = (t['due_date'] as Timestamp?)?.toDate();

            if (status == 'done') {
              done++;
            } else if (status == 'todo' || status == 'on_hold') {
              pending++;
            }
            if (status != 'done' && due != null && due.isBefore(now)) overdue++;
          }

          final progress = total == 0 ? 0.0 : done / total;

          _pendingPerProject[project.id] = pending;
          _overduePerProject[project.id] = overdue;
          state.totalPending.value = _pendingPerProject.values.fold(
            0,
            (a, b) => a + b,
          );
          state.totalDueDate.value = _overduePerProject.values.fold(
            0,
            (a, b) => a + b,
          );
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

  void _listenProjectPrediction(ProjectModel project) {
    if (_predictionListeners.containsKey(project.id)) return;

    final sub = _db
        .collection('projects')
        .doc(project.id)
        .collection('predictions')
        .doc('latest')
        .snapshots()
        .listen((predSnap) async {
          if (!predSnap.exists) return;

          final delayRisk = predSnap['delay_risk'] ?? 0;

          if (delayRisk != 2) {
            if (state.riskAlert.value?.projectId == project.id) {
              state.riskAlert.value = null;
            }
            return;
          }

          final assessSnap = await _db
              .collection('projects')
              .doc(project.id)
              .collection('assessments')
              .doc('latest')
              .get();

          String topFactor = 'Proyek berisiko tinggi mengalami keterlambatan';
          if (assessSnap.exists) {
            final assessment = AssessmentData.fromFirestore(assessSnap);
            final riskProbability = (predSnap['risk_probability'] ?? 0.0)
                .toDouble();
            final result = await RuleEngine.evaluate(
              assessment,
              riskProbability,
            );
            if (result.factors.isNotEmpty) {
              topFactor = result.factors.first.description;
            }
          }

          state.riskAlert.value = RiskAlert(
            projectId: project.id,
            projectName: project.name,
            delayRisk: delayRisk,
            riskProbability: (predSnap['risk_probability'] ?? 0.0).toDouble(),
            topFactor: topFactor,
            predictedAt: (predSnap['predicted_at'] as Timestamp).toDate(),
          );
        });

    _predictionListeners[project.id] = sub;
  }

  @override
  void onClose() {
    for (final sub in _taskListeners.values) {
      sub.cancel();
    }
    for (final sub in _predictionListeners.values) sub.cancel();
    _taskListeners.clear();
    _predictionListeners.clear();
    super.onClose();
  }
}
