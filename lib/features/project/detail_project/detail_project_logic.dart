import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

import '../../../data/models/prediction_model.dart';
import '../../../data/models/project_model.dart';
import '../../../data/models/task_model.dart';
import 'detail_project_state.dart';

class DetailProjectLogic extends GetxController {
  final DetailProjectState state = DetailProjectState();
  final _db = FirebaseFirestore.instance;

  late final String projectId;

  @override
  void onInit() {
    super.onInit();
    projectId = Get.arguments['projectId'];
    fetchAll();
  }

  void fetchAll() async {
    state.isLoading.value = true;
    await Future.wait([
      fetchProject(),
      fetchTasks(),
      fetchLatestPrediction(),
    ]);
    state.isLoading.value = false;
  }

  Future<void> fetchProject() async {
    final doc = await _db.collection('projects').doc(projectId).get();
    state.project.value = ProjectModel.fromFirestore(doc);
  }

  Future<void> fetchTasks() async {
    final snap = await _db
        .collection('projects')
        .doc(projectId)
        .collection('tasks')
        .where('is_deleted', isEqualTo: false)
        .get();
    state.tasks.value = snap.docs
        .map((doc) => TaskModel.fromFirestore(doc))
        .toList();
  }

  Future<void> fetchLatestPrediction() async {
    final snap = await _db
        .collection('projects')
        .doc(projectId)
        .collection('predictions')
        .orderBy('predicted_at', descending: true)
        .limit(1)
        .get();

    if (snap.docs.isNotEmpty) {
      state.prediction.value = PredictionModel.fromFirestore(snap.docs.first);
    }
  }

  // Hitung progress dari tasks
  double get progress {
    if (state.tasks.isEmpty) return 0.0;
    final done = state.tasks.where((t) => t.status == 'done').length;
    return done / state.tasks.length;
  }

  // Risk level dari delay_risk
  String get riskLevel {
    final pred = state.prediction.value;
    if (pred == null) return '-';
    if (pred.delayRisk == 0) return 'Rendah';
    if (pred.delayRisk == 1) return 'Sedang';
    return 'Tinggi';
  }

  String get statusLabel {
    switch (state.project.value?.status) {
      case 'active': return 'On Track';
      case 'on_hold': return 'On Hold';
      case 'completed': return 'Completed';
      default: return '-';
    }
  }
}
