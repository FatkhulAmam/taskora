import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../themes/colors.dart';
import 'app_dialog.dart';

class ConfirmDeleteDialog {
  ConfirmDeleteDialog._();

  static void show({
    required String title,
    required String message,
    required VoidCallback onConfirm,
  }) {
    AppDialog.show(
      icon: Icons.delete_outline_rounded,
      iconColor: AppColors.danger,
      iconBg: AppColors.danger.withOpacity(0.1),
      title: title,
      message: message,
      cancelLabel: 'Batal',
      confirmLabel: 'Hapus',
      confirmColor: AppColors.danger,
      onCancel: () => Get.back(),
      onConfirm: onConfirm,
    );
  }
}