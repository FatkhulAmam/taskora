import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:taskora/features/project/detail_project/widget/add_member_sheet.dart';

import '../../../data/models/prediction_model.dart';
import '../../../data/models/project_model.dart';
import '../../../data/models/task_model.dart';
import '../../../routes/app_routes.dart';
import '../../../utils/app_snackbar.dart';
import '../../../utils/confirm_delete_dialog.dart';
import '../../../utils/rule_engine.dart';
import 'detail_project_state.dart';

class DetailProjectLogic extends GetxController {
  final DetailProjectState state = DetailProjectState();
  final _db = FirebaseFirestore.instance;
  bool get isPM => state.project.value?.pmId == FirebaseAuth.instance.currentUser?.uid;

  late final String projectId;

  @override
  void onInit() {
    super.onInit();
    projectId = Get.arguments['projectId'];
    fetchAll();
  }

  void fetchAll() async {
    state.isLoading.value = true;
    listenProject();
    listenTasks();
    listenLatestPrediction();
    state.isLoading.value = false;
  }

  void listenProject() {
    _db.collection('projects').doc(projectId).snapshots().listen((doc) {
      if (doc.exists) {
        state.project.value = ProjectModel.fromFirestore(doc);
      }
    });
  }

  void listenTasks() {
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

  void listenLatestPrediction() {
    _db
        .collection('projects')
        .doc(projectId)
        .collection('predictions')
        .doc('latest')
        .snapshots()
        .listen((predSnap) async {
          if (!predSnap.exists) return;

          final assessSnap = await _db
              .collection('projects')
              .doc(projectId)
              .collection('assessments')
              .doc('latest')
              .get();

          PredictionModel prediction = PredictionModel.fromFirestore(predSnap);

          if (assessSnap.exists) {
            prediction = PredictionModel(
              id: prediction.id,
              projectId: prediction.projectId,
              assessmentId: prediction.assessmentId,
              delayRisk: prediction.delayRisk,
              riskProbability: prediction.riskProbability,
              predictedAt: prediction.predictedAt,
              assessment: AssessmentData.fromFirestore(assessSnap),
            );

            final result = await RuleEngine.evaluate(
              prediction.assessment!,
              prediction.riskProbability,
            );
            state.factors.value = result.factors;
            state.recommendations.value = result.recommendations;
          }

          state.prediction.value = prediction;
        });
  }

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
      case 'active':
        return 'On Track';
      case 'on_hold':
        return 'On Hold';
      case 'completed':
        return 'Completed';
      default:
        return '-';
    }
  }

  Future<void> deleteProject() async {
    try {
      await _db.collection('projects').doc(projectId).update({
        'is_deleted': true,
        'deleted_at': FieldValue.serverTimestamp(),
      });
      Get.offAllNamed(Routes.MAIN); // kembali ke home
      AppSnackbar.error('Project Dihapus', 'Project berhasil dihapus');
    } catch (e) {
      AppSnackbar.error('Gagal', 'Gagal menghapus project: $e');
    }
  }

  void showDeleteProjectDialog() {
    ConfirmDeleteDialog.show(
      title: 'Hapus Project',
      message:
          'Project yang dihapus tidak akan muncul lagi. Yakin ingin menghapus?',
      onConfirm: deleteProject,
    );
  }

  void showAddMemberSheet() async {
    final allUsers = await _db.collection('users').get();
    final currentMemberIds =
        state.project.value?.members.map((m) => m['uid'] as String).toList() ??
        [];

    final available = allUsers.docs
        .where((doc) => !currentMemberIds.contains(doc.id))
        .toList();

    if (available.isEmpty) {
      AppSnackbar.warning('Info', 'Tidak ada user lain yang bisa ditambahkan');
      return;
    }

    AddMemberSheet.show(
      users: available,
      onAdd: (uid, name, role) => addMember(uid: uid, name: name, role: role),
    );
  }

  Future<void> addMember({
    required String uid,
    required String name,
    required String role,
  }) async {
    try {
      await _db.collection('projects').doc(projectId).update({
        'members': FieldValue.arrayUnion([
          {'uid': uid, 'name': name, 'role': role},
        ]),
      });
      await _db.collection('notifications').add({
        'user_id': uid,
        'title': 'Ditambahkan ke Project',
        'message': 'Kamu ditambahkan ke project ${state.project.value?.name}',
        'type': 'task_assigned',
        'project_id': projectId,
        'task_id': null,
        'is_read': false,
        'created_at': FieldValue.serverTimestamp(),
      });
      AppSnackbar.success('Berhasil', '$name berhasil ditambahkan ke project');
    } catch (e) {
      AppSnackbar.error('Gagal', 'Gagal menambahkan anggota: $e');
    }
  }

  Future<void> removeMember(String uid) async {
    try {
      final member = state.project.value?.members.firstWhere(
        (m) => m['uid'] == uid,
      );
      if (member == null) return;

      await _db.collection('projects').doc(projectId).update({
        'members': FieldValue.arrayRemove([member]),
      });

      AppSnackbar.success('Berhasil', 'Anggota berhasil dihapus dari project');
    } catch (e) {
      AppSnackbar.error('Gagal', 'Gagal menghapus anggota: $e');
    }
  }
}
