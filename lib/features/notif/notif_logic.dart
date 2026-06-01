import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:taskora/routes/app_routes.dart';

import '../../data/models/notif_model.dart';
import 'notif_state.dart';

class NotifLogic extends GetxController {
  final NotifState state = NotifState();
  final _db = FirebaseFirestore.instance;
  final _uid = FirebaseAuth.instance.currentUser!.uid;

  @override
  void onInit() {
    super.onInit();
    listenNotifs();
  }

  void listenNotifs() {
    _db
        .collection('notifications')
        .where('user_id', isEqualTo: _uid)
        .orderBy('created_at', descending: true)
        .snapshots()
        .listen((snap) {
          state.notifs.value = snap.docs
              .map((doc) => NotifModel.fromFirestore(doc))
              .toList();
          state.isLoading.value = false;
        });
  }

  // ─── Getters ─────────────────────────────────────────
  int get unreadCount => state.notifs.where((n) => !n.isRead).length;

  List<NotifModel> get filteredNotifs {
    switch (state.selectedFilter.value) {
      case 1:
        return state.notifs.where((n) => !n.isRead).toList();
      case 2:
        return state.notifs.where((n) => n.isRead).toList();
      default:
        return state.notifs.toList();
    }
  }

  // Grouping berdasarkan created_at
  List<NotifModel> get todayNotifs {
    final now = DateTime.now();
    return filteredNotifs
        .where(
          (n) =>
              n.createdAt.year == now.year &&
              n.createdAt.month == now.month &&
              n.createdAt.day == now.day,
        )
        .toList();
  }

  List<NotifModel> get yesterdayNotifs {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return filteredNotifs
        .where(
          (n) =>
              n.createdAt.year == yesterday.year &&
              n.createdAt.month == yesterday.month &&
              n.createdAt.day == yesterday.day,
        )
        .toList();
  }

  List<NotifModel> get olderNotifs {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return filteredNotifs
        .where(
          (n) => n.createdAt.isBefore(
            DateTime(yesterday.year, yesterday.month, yesterday.day),
          ),
        )
        .toList();
  }

  // ─── Methods ─────────────────────────────────────────
  void selectFilter(int index) => state.selectedFilter.value = index;

  Future<void> markAsRead(String id) async {
    await _db.collection('notifications').doc(id).update({'is_read': true});
  }

  Future<void> markAllAsRead() async {
    final batch = _db.batch();
    final unread = state.notifs.where((n) => !n.isRead).toList();
    for (final notif in unread) {
      batch.update(_db.collection('notifications').doc(notif.id), {
        'is_read': true,
      });
    }
    await batch.commit();
  }

  void onSeeDetail(NotifModel notif) {
    markAsRead(notif.id);

    switch (notif.type) {
      case 'risk_alert':
        if (notif.projectId != null) {
          Get.toNamed(Routes.PREDIC, arguments: {'projectId': notif.projectId});
        }
        break;

      case 'deadline':
      case 'task_assigned':
        if (notif.taskId != null && notif.projectId != null) {
          Get.toNamed(
            Routes.TASK_DETAIL,
            arguments: {'projectId': notif.projectId, 'taskId': notif.taskId},
          );
        } else if (notif.projectId != null) {
          Get.toNamed(
            Routes.DETAIL_PROJECT,
            arguments: {'projectId': notif.projectId},
          );
        }
        break;

      default:
        if (notif.projectId != null) {
          Get.toNamed(
            Routes.DETAIL_PROJECT,
            arguments: {'projectId': notif.projectId},
          );
        }
    }
  }

  String timeLabel(DateTime createdAt) {
    final now = DateTime.now();
    final diff = now.difference(createdAt);

    if (diff.inMinutes < 60) return '${diff.inMinutes} menit';
    if (diff.inHours < 24) return '${diff.inHours} jam';
    if (diff.inDays == 1) return 'Kemarin';
    return '${diff.inDays} hari';
  }
}
