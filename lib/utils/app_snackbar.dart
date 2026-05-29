import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../themes/colors.dart';

class AppSnackbar {
  AppSnackbar._();

  static void success(String title, String message) {
    Get.snackbar(
      title,
      message,
      backgroundColor: AppColors.primaryBg,
      colorText: AppColors.primaryDark,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      borderRadius: 10,
    );
  }

  static void error(String title, String message) {
    Get.snackbar(
      title,
      message,
      backgroundColor: AppColors.dangerBg,
      colorText: AppColors.danger,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      borderRadius: 10,
    );
  }

  static void warning(String title, String message) {
    Get.snackbar(
      title,
      message,
      backgroundColor: AppColors.warningBg,
      colorText: AppColors.warning,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      borderRadius: 10,
    );
  }
}