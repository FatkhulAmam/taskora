import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../themes/colors.dart';

class CreateEditProjectState {
  // ─── Form ───────────────────────────────────────────
  final formKey = GlobalKey<FormState>();
  final namaController = TextEditingController();
  final deskripsiController = TextEditingController();
  final sprintController = TextEditingController();

  // ─── State ──────────────────────────────────────────
  final tanggalMulai = DateTime(2026, 8, 19).obs;
  final tanggalSelesai = DateTime(2026, 8, 19).obs;
  final selectedColorIndex = 0.obs;
  final isLoading = false.obs;

  final isFormValid = false.obs;
  final hasChanges = false.obs;

  // ─── Config ─────────────────────────────────────────
  final List<Color> labelColors = const [
    AppColors.info,
    AppColors.danger,
    AppColors.primary,
    AppColors.warning,
  ];

  final List<String> months = const [
    'Januari', 'Februari', 'Maret',    'April',    'Mei',      'Juni',
    'Juli',    'Agustus',  'September', 'Oktober',  'November', 'Desember',
  ];
}
