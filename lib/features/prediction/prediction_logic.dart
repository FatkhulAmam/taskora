import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:taskora/utils/app_snackbar.dart';
import '../../core/services/api_service.dart';
import '../../data/repository/prediction_repository.dart';
import '../../themes/colors.dart';
import '../../utils/rule_engine.dart';
import 'prediction_state.dart';

class PredictionLogic extends GetxController {
  final PredictionState state = PredictionState();
  final _repo = PredictionRepository();

  late final String projectId;
  late final String projectName;
  StreamSubscription? _sub;

  @override
  void onInit() {
    super.onInit();
    projectId = Get.arguments?['projectId'] ?? '';
    projectName = Get.arguments?['projectName'] ?? '';
    _listenPrediction();
  }

  @override
  void onClose() {
    _sub?.cancel();
    super.onClose();
  }

  void _listenPrediction() {
    if (projectId.isEmpty) return;

    _sub = _repo.listenPrediction(projectId).listen((prediction) async {
      if (prediction == null) return;

      if (prediction.assessment != null) {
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

  Future<void> revisedPrediction() async {
    state.isRefreshing.value = true;

    final success = await ApiService.revisedPrediction(projectId);

    state.isRefreshing.value = false;

    if (success) {
      AppSnackbar.success(
        'Prediksi Diperbarui',
        'Hasil prediksi berhasil diperbarui',
      );
    } else {
      AppSnackbar.error('Gagal', 'Tidak dapat menghubungi server, coba lagi');
    }
  }

  String get riskLabelUpper {
    switch (state.prediction.value?.riskLevel) {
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
    switch (state.prediction.value?.riskLevel) {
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

  double get confidenceValue => state.prediction.value?.riskProbability ?? 0.0;

  String get confidenceLabel {
    final pct = ((confidenceValue) * 100).toStringAsFixed(0);
    return 'Confidence $pct% · Random Forest';
  }

  Color factorColor(String level) {
    switch (level) {
      case 'high':
        return AppColors.danger;
      case 'medium':
        return AppColors.warning;
      case 'low':
        return AppColors.primary;
      default:
        return AppColors.grey;
    }
  }

  String factorLabel(String level) {
    switch (level) {
      case 'high':
        return 'Tinggi';
      case 'medium':
        return 'Sedang';
      case 'low':
        return 'Rendah';
      default:
        return level;
    }
  }
}
