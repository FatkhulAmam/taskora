import 'package:get/get.dart';

import '../../data/models/notif_model.dart';
import 'notif_state.dart';

class NotifLogic extends GetxController {
  final NotifState state = NotifState();

  final _allNotifs = <NotifModel>[
    // ── Hari ini ────────────────────────────────────────
    NotifModel(
      id: '1',
      type: NotifType.riskHigh,
      title: 'Resiko HIGH terdeteksi',
      subtitle: 'Taskora Mobile App',
      projectName: 'Taskora Mobile App',
      timeLabel: '2 menit',
      isRead: false,
      riskDetail: 'Deadline 3 hari lagi, 40% task belum mulai',
    ),
    NotifModel(
      id: '2',
      type: NotifType.deadlineDekat,
      title: 'Deadline mendekat',
      subtitle: 'Task "**Desain Dashboard**" jatuh tempo dalam 2 hari',
      projectName: 'TASKORA Mobile App',
      timeLabel: '1 jam',
      isRead: false,
    ),
    // ── Kemarin ─────────────────────────────────────────
    NotifModel(
      id: '3',
      type: NotifType.taskSelesai,
      title: 'Task Diselesaikan',
      subtitle: '**Mamat** menyelesikan task "**Slicing PM Dashboard home page**"',
      projectName: 'TASKORA Mobile App',
      timeLabel: 'Kemarin',
      isRead: true,
    ),
    NotifModel(
      id: '4',
      type: NotifType.komentarBaru,
      title: 'Komentar Baru',
      subtitle: '**Fatkhul Amam** menambahkan komentar di task "**Slicing PM Dashboard home page**"',
      projectName: 'TASKORA Mobile App',
      timeLabel: 'Kemarin',
      isRead: true,
      commentText: '"Pastikan design sudah sesuai dengan update terbaru"',
      authorInitials: 'FA',
    ),
  ].obs;

  // ─── Getters ─────────────────────────────────────────
  int get unreadCount => _allNotifs.where((n) => !n.isRead).length;

  List<NotifModel> get filteredNotifs {
    switch (state.selectedFilter.value) {
      case 1: return _allNotifs.where((n) => !n.isRead).toList();
      case 2: return _allNotifs.where((n) => n.isRead).toList();
      default: return _allNotifs.toList();
    }
  }

  // Grouping berdasarkan timeLabel
  List<NotifModel> get todayNotifs =>
      filteredNotifs.where((n) => n.timeLabel != 'Kemarin').toList();

  List<NotifModel> get yesterdayNotifs =>
      filteredNotifs.where((n) => n.timeLabel == 'Kemarin').toList();

  // ─── Methods ─────────────────────────────────────────
  void selectFilter(int index) => state.selectedFilter.value = index;

  void markAsRead(String id) {
    final index = _allNotifs.indexWhere((n) => n.id == id);
    if (index != -1) {
      _allNotifs[index] = _allNotifs[index].copyWith(isRead: true);
    }
  }

  void markAllAsRead() {
    for (int i = 0; i < _allNotifs.length; i++) {
      _allNotifs[i] = _allNotifs[i].copyWith(isRead: true);
    }
  }

  void onLihatDetail(NotifModel notif) {
    markAsRead(notif.id);
    // TODO: Get.toNamed(Routes.prediction);
  }
}
