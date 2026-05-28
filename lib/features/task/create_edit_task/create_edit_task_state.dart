import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../themes/colors.dart';

class CreateEditTaskState {
  var isEdit = false.obs;

  // ─── Form ────────────────────────────────────────────
  final formKey = GlobalKey<FormState>();
  final namaController = TextEditingController();
  final deskripsiController = TextEditingController();

  // ─── State ───────────────────────────────────────────
  final selectedAssigneeIndex = 0.obs;
  final selectedPriority = 0.obs; // 0=Tinggi | 1=Sedang | 2=Rendah
  final tanggalMulai = DateTime(2026, 8, 19).obs;
  final tanggalSelesai = DateTime(2026, 8, 19).obs;
  final isLoading = false.obs;
  final isAssigneeDropdownOpen = false.obs;

  // ─── Config ──────────────────────────────────────────
  final assignees = [
    {'name': 'Fathul Amam', 'initials': 'FA'},
    {'name': 'Majnar Jaede', 'initials': 'MJ'},
    {'name': 'Dominic Saint', 'initials': 'DS'},
  ];

  final priorities = [
    {'label': 'Tinggi', 'color': AppColors.danger,  'bg': AppColors.dangerBg},
    {'label': 'Sedang', 'color': AppColors.warning,  'bg': AppColors.warningBg},
    {'label': 'Rendah', 'color': AppColors.primary,  'bg': AppColors.primaryBg},
  ];

  final List<String> months = const [
    'Januari', 'Februari', 'Maret',    'April',    'Mei',      'Juni',
    'Juli',    'Agustus',  'September', 'Oktober',  'November', 'Desember',
  ];
}
