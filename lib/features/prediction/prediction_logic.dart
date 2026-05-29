import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:taskora/features/prediction/prediction_state.dart';

import '../../data/models/prediction_model.dart';
import '../../themes/colors.dart';

class PredictionLogic extends GetxController {
  final PredictionState state = PredictionState();

  // ─── Init ────────────────────────────────────────────
  @override
  void onInit() {
    super.onInit();
    _loadDummyData();
  }

  void _loadDummyData() {
    // state.prediction.value = PredictionModel(
    //   projectName: 'Taskora Mobile App',
    //   timeAgo: '2 jam lalu',
    //   riskLevel: 'tinggi',
    //   confidence: 0.87,
    //   modelName: 'Random Forest',
    //   factors: [
    //     RiskFactor(description: '40% task belum dimulai', level: 'tinggi'),
    //     RiskFactor(description: 'Sisa 3 hari menuju deadline', level: 'sedang'),
    //     RiskFactor(description: '2 task overdue sebelumnya', level: 'sedang'),
    //   ],
    //   recommendations: [
    //     'Percepat assignment task yang belum dimulai ke developer tersedia.',
    //     'Pertimbangkan realokasi resource atau negosiasi deadline sprint.',
    //     'Lakukan daily standup untuk pantau progress dan blockers tim.',
    //   ],
    // );
  }

  // ─── Computed ────────────────────────────────────────
  String get riskLabelUpper {
    switch ("state.prediction.value?.riskLevel") {
      case 'tinggi':
        return 'TINGGI';
      case 'sedang':
        return 'SEDANG';
      case 'rendah':
        return 'RENDAH';
      default:
        return '-';
    }
  }

  Color get riskColor {
    switch ("state.prediction.value?.riskLevel") {
      case 'tinggi':
        return AppColors.danger;
      case 'sedang':
        return AppColors.warning;
      case 'rendah':
        return AppColors.primary;
      default:
        return AppColors.grey;
    }
  }

  // double get confidenceValue => state.prediction.value?.confidence ?? 0.0;
  double get confidenceValue => 0.0;

  String get confidenceLabel {
    // final pct = ((state.prediction.value?.confidence ?? 0) * 100).toStringAsFixed(0);
    final pct = ((0) * 100).toStringAsFixed(0);
    // return 'Confidance $pct% - ${state.prediction.value?.modelName ?? ''}';
    return 'Confidance $pct% - ${''}';
  }

  Color factorColor(String level) {
    switch (level) {
      case 'tinggi':
        return AppColors.danger;
      case 'sedang':
        return AppColors.warning;
      case 'rendah':
        return AppColors.primary;
      default:
        return AppColors.grey;
    }
  }

  String factorLabel(String level) {
    switch (level) {
      case 'tinggi':
        return 'Tinggi';
      case 'sedang':
        return 'Sedang';
      case 'rendah':
        return 'Rendah';
      default:
        return level;
    }
  }

  // ─── Actions ─────────────────────────────────────────
  Future<void> prediksiUlang() async {
    state.isRefreshing.value = true;
    // TODO: panggil Flask API endpoint /predict
    await Future.delayed(const Duration(seconds: 2));
    _loadDummyData();
    state.isRefreshing.value = false;

    Get.snackbar(
      'Prediksi Diperbarui',
      'Hasil prediksi berhasil diperbarui',
      backgroundColor: AppColors.primaryBg,
      colorText: AppColors.primaryDark,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      borderRadius: 10,
    );
  }
}
